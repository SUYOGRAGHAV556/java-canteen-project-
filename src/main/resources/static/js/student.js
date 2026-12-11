// ==============================================================================
// SMART CANTEEN - STUDENT MOBILE-FIRST PORTAL CONTROLLER
// Real-Time Preparation Timer & Indian Campus Experience
// ==============================================================================

const state = {
    menuItems: [],
    cart: {}, // { itemId: quantity }
    currentCategory: 'ALL',
    searchQuery: '',
    dietaryFilter: 'ALL',
    quickPrepOnly: false,
    selectedPickupTime: 'ASAP (10-15m)',
    selectedPaymentMethod: 'CASH_COUNTER',
    activeOrder: null, // Holds currently tracked order object
    activeTrackingOrderNumber: null,
    orderSubscription: null,
    trackerTimerInterval: null,
    paymentQrTimerInterval: null,
    paymentQrSecondsRemaining: 300,
    upiIntentTimerInterval: null,
    upiIntentSecondsRemaining: 120,
    upiPaymentVerified: false,
    stompClient: null
};

// Initialize on DOM Ready
document.addEventListener('DOMContentLoaded', () => {
    fetchMenuItems();
    connectWebSocket();
    checkStoredActiveOrder();
});

// ------------------------------------------------------------------------------
// PERSISTENT ACTIVE ORDER RESTORATION
// ------------------------------------------------------------------------------
function checkStoredActiveOrder() {
    const savedOrderNumber = localStorage.getItem('smart_canteen_active_order');
    if (savedOrderNumber) {
        fetchOrderByNumber(savedOrderNumber, false);
    }
}

// ------------------------------------------------------------------------------
// WEBSOCKET (STOMP / SOCKJS) REAL-TIME SYNC
// ------------------------------------------------------------------------------
function connectWebSocket() {
    try {
        const socket = new SockJS('/ws-canteen');
        state.stompClient = Stomp.over(socket);
        state.stompClient.debug = null; // Disable debug noise in console

        state.stompClient.connect({}, () => {
            console.log('✅ Connected to Canteen WebSocket Broker');
            state.orderSubscription = null;

            // 1. Subscribe to Menu Updates (Real-time item sold-out toggles from Admin)
            state.stompClient.subscribe('/topic/menu-updates', (message) => {
                const event = JSON.parse(message.body);
                console.log('📢 Menu Item Updated:', event);
                handleMenuItemToggle(event.payload);
            });

            subscribeToActiveOrder();

        }, (err) => {
            console.warn('WebSocket connection failed, retrying in 4s...', err);
            setTimeout(connectWebSocket, 4000);
        });
    } catch (e) {
        console.error('Error initiating WebSocket:', e);
    }
}

function handleMenuItemToggle(updatedItem) {
    const idx = state.menuItems.findIndex(i => i.id === updatedItem.id);
    if (idx !== -1) {
        state.menuItems[idx] = updatedItem;
        if (!updatedItem.available && state.cart[updatedItem.id]) {
            delete state.cart[updatedItem.id];
            updateCartUI();
        }
        renderMenuItems();
    }
}

// ------------------------------------------------------------------------------
// API CALLS: MENU & WALLET
// ------------------------------------------------------------------------------
async function fetchMenuItems() {
    try {
        const res = await fetch('/api/menu');
        if (!res.ok) throw new Error('Failed to load menu');
        state.menuItems = await res.json();
        renderMenuItems();
    } catch (err) {
        console.error('Error fetching menu:', err);
        document.getElementById('menuGrid').innerHTML = `
            <div class="col-span-full py-12 text-center text-red-500 bg-red-50 rounded-2xl p-6 border border-red-200">
                <p class="font-bold mb-1">Failed to load menu items</p>
                <p class="text-xs text-red-600 mb-3">${err.message}</p>
                <button onclick="fetchMenuItems()" class="px-4 py-2 bg-red-600 text-white rounded-xl text-xs font-bold">Retry</button>
            </div>
        `;
    }
}

// ------------------------------------------------------------------------------
// RENDERING MENU ITEMS
// ------------------------------------------------------------------------------
function renderMenuItems() {
    const container = document.getElementById('menuGrid');
    const filtered = state.menuItems.filter(item => {
        const isVeg = item.veg ?? item.isVeg;
        // Category filter
        if (state.currentCategory !== 'ALL' && item.category !== state.currentCategory) return false;
        // Search filter
        if (state.searchQuery) {
            const query = state.searchQuery.toLowerCase();
            const matchName = item.name.toLowerCase().includes(query);
            const matchDesc = item.description ? item.description.toLowerCase().includes(query) : false;
            if (!matchName && !matchDesc) return false;
        }
        // Dietary filter
        if (state.dietaryFilter === 'VEG' && !isVeg) return false;
        if (state.dietaryFilter === 'NON_VEG' && isVeg) return false;
        // Quick prep filter
        if (state.quickPrepOnly && item.prepTimeMinutes > 8) return false;

        return true;
    });

    document.getElementById('itemsCountBadge').textContent = state.menuItems.length === 0
        ? 'Menu temporarily unavailable'
        : `Showing ${filtered.length} authentic dish${filtered.length === 1 ? '' : 'es'}`;

    if (filtered.length === 0) {
        container.innerHTML = state.menuItems.length === 0
            ? `
                <div class="col-span-full py-16 text-center text-slate-400 bg-white rounded-3xl p-8 border border-slate-100 shadow-sm">
                    <div class="text-3xl mb-2">🍽️</div>
                    <p class="font-bold text-slate-700 mb-1">The menu is temporarily unavailable</p>
                    <p class="text-xs text-slate-400 mb-4">Please try loading the menu again in a moment.</p>
                    <button onclick="fetchMenuItems()" class="px-4 py-2 bg-orange-500 hover:bg-orange-600 text-white rounded-xl text-xs font-bold transition">Reload menu</button>
                </div>
            `
            : `
                <div class="col-span-full py-16 text-center text-slate-400 bg-white rounded-3xl p-8 border border-slate-100 shadow-sm">
                    <div class="text-3xl mb-2">🍽️</div>
                    <p class="font-bold text-slate-700 mb-1">No dishes found matching your filters</p>
                    <p class="text-xs text-slate-400">Try changing your search term or category pills above.</p>
                </div>
            `;
        return;
    }

    container.innerHTML = filtered.map(item => {
        const isVeg = item.veg ?? item.isVeg;
        const qty = state.cart[item.id] || 0;
        const isSoldOut = !item.available;

        return `
            <article class="group bg-white rounded-[1.75rem] p-3 border border-slate-200/80 shadow-sm hover:shadow-xl hover:shadow-orange-900/10 hover:-translate-y-0.5 transition-all duration-200 flex flex-col justify-between relative overflow-hidden h-full ${isSoldOut ? 'opacity-65 grayscale-20 bg-slate-50' : ''}">
                
                <!-- Sold Out Banner -->
                ${isSoldOut ? `
                    <div class="absolute top-3 right-3 z-10 bg-rose-600 text-white text-[10px] font-extrabold px-2.5 py-1 rounded-full uppercase tracking-wider shadow-sm">
                        Sold Out
                    </div>
                ` : ''}

                <!-- Food Thumbnail Image -->
                <div class="relative w-full h-48 rounded-[1.35rem] overflow-hidden mb-3 bg-slate-100">
                    <img src="${item.imageUrl || 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=500'}"
                         alt="${item.name}" 
                         loading="lazy"
                         onerror="this.onerror=null;this.src='https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=500';"
                         class="w-full h-full object-cover group-hover:scale-105 transition duration-500">
                    <div class="absolute inset-x-0 bottom-0 h-16 bg-gradient-to-t from-slate-950/40 to-transparent"></div>
                    
                    <!-- Dietary Tag & Prep Badge -->
                    <div class="absolute bottom-2 left-2 flex items-center gap-1.5">
                        <span class="bg-white/95 backdrop-blur px-2 py-0.5 rounded-md text-[10px] font-bold text-slate-800 shadow-xs flex items-center gap-1">
                            ${isVeg ? '<span class="w-2 h-2 rounded-full bg-emerald-600"></span> Veg' : '<span class="w-2 h-2 rounded-full bg-rose-600"></span> Non-Veg'}
                        </span>
                        <span class="bg-white/95 backdrop-blur px-2 py-0.5 rounded-md text-[10px] font-bold text-slate-700 shadow-xs flex items-center gap-1">
                            <span>⚡</span> ${item.prepTimeMinutes || 8} mins
                        </span>
                    </div>
                </div>

                <!-- Info -->
                <div class="flex-1 flex flex-col justify-between">
                    <div>
                        <h3 class="font-extrabold text-slate-900 text-[15px] leading-snug mb-1.5">${item.name}</h3>
                        <p class="text-xs text-slate-500 line-clamp-2 leading-relaxed mb-3">${item.description || ''}</p>
                    </div>

                    <!-- Price & Add Stepper -->
                    <div class="flex items-center justify-between pt-3 border-t border-slate-100">
                        <div class="rounded-xl bg-orange-50 px-3 py-1.5">
                            <span class="block text-[9px] text-orange-700/70 font-bold uppercase tracking-wider">Price</span>
                            <div class="text-base font-extrabold text-slate-900">₹${Number(item.price).toFixed(2)}</div>
                        </div>

                        <!-- Stepper / Add Button -->
                        ${isSoldOut ? `
                            <button disabled class="px-3.5 py-1.5 bg-slate-200 text-slate-400 font-bold text-xs rounded-xl cursor-not-allowed">
                                Sold Out
                            </button>
                        ` : qty === 0 ? `
                            <button onclick="addToCart(${item.id})" class="px-4 py-2.5 bg-orange-500 hover:bg-orange-600 text-white rounded-xl font-extrabold text-xs transition active:scale-95 flex items-center gap-1 shadow-md shadow-orange-500/20">
                                <span>+ Add</span>
                            </button>
                        ` : `
                            <div class="flex items-center bg-orange-500 text-white rounded-xl shadow-md shadow-orange-500/25 p-0.5">
                                <button onclick="removeFromCart(${item.id})" class="w-7 h-7 flex items-center justify-center font-bold text-sm hover:bg-orange-600 rounded-lg active:scale-90">-</button>
                                <span class="w-6 text-center text-xs font-bold font-mono">${qty}</span>
                                <button onclick="addToCart(${item.id})" class="w-7 h-7 flex items-center justify-center font-bold text-sm hover:bg-orange-600 rounded-lg active:scale-90">+</button>
                            </div>
                        `}
                    </div>
                </div>

            </article>
        `;
    }).join('');
}

// ------------------------------------------------------------------------------
// CART MANAGEMENT
// ------------------------------------------------------------------------------
function addToCart(itemId) {
    const item = state.menuItems.find(i => i.id === itemId);
    if (!item || !item.available) return;

    state.cart[itemId] = (state.cart[itemId] || 0) + 1;
    resetUpiPaymentVerification();
    updateCartUI();
    renderMenuItems();
}

function removeFromCart(itemId) {
    if (state.cart[itemId]) {
        state.cart[itemId] -= 1;
        if (state.cart[itemId] <= 0) {
            delete state.cart[itemId];
        }
    }
    resetUpiPaymentVerification();
    updateCartUI();
    renderMenuItems();
}

function getCartCalculations() {
    let totalItems = 0;
    let totalPrice = 0;

    for (const [idStr, qty] of Object.entries(state.cart)) {
        const item = state.menuItems.find(i => i.id === Number(idStr));
        if (item) {
            totalItems += qty;
            totalPrice += item.price * qty;
        }
    }
    return { totalItems, totalPrice };
}

function updateCartUI() {
    const { totalItems, totalPrice } = getCartCalculations();
    const floatingBar = document.getElementById('floatingCartBar');
    const countBadge = document.getElementById('cartCountBadge');
    const totalDisplay = document.getElementById('cartTotalDisplay');

    if (totalItems > 0) {
        floatingBar.classList.remove('hidden');
        countBadge.textContent = totalItems;
        totalDisplay.textContent = `₹${totalPrice.toFixed(2)}`;
    } else {
        floatingBar.classList.add('hidden');
    }
}

// ------------------------------------------------------------------------------
// 2-CLICK CHECKOUT MODAL
// ------------------------------------------------------------------------------
function openCheckoutModal() {
    const { totalItems, totalPrice } = getCartCalculations();
    if (totalItems === 0) return;

    renderCheckoutItems();

    document.getElementById('checkoutModal').classList.remove('hidden');
}

function renderCheckoutItems() {
    const listEl = document.getElementById('checkoutItemsList');
    listEl.innerHTML = Object.entries(state.cart).map(([idStr, qty]) => {
        const item = state.menuItems.find(i => i.id === Number(idStr));
        if (!item) return '';
        const sub = item.price * qty;
        return `
            <div class="flex items-center justify-between py-1 border-b border-slate-100 last:border-0">
                <div class="flex items-center gap-2">
                    <div class="flex items-center bg-white border border-slate-200 rounded-lg">
                        <button type="button" onclick="changeCheckoutQuantity(${item.id}, -1)" aria-label="Remove one ${item.name}" class="w-7 h-7 text-slate-600 hover:bg-slate-100 rounded-l-lg font-bold">−</button>
                        <span class="w-6 text-center text-[11px] font-bold text-slate-800">${qty}</span>
                        <button type="button" onclick="changeCheckoutQuantity(${item.id}, 1)" aria-label="Add one ${item.name}" class="w-7 h-7 text-slate-600 hover:bg-slate-100 rounded-r-lg font-bold">+</button>
                    </div>
                    <span class="text-xs font-semibold text-slate-800">${item.name}</span>
                </div>
                <span class="text-xs font-bold text-slate-900">₹${sub.toFixed(2)}</span>
            </div>
        `;
    }).join('');

    const { totalItems, totalPrice } = getCartCalculations();
    listEl.setAttribute('aria-label', `${totalItems} items in order`);
    document.getElementById('checkoutTotalAmount').textContent = `₹${totalPrice.toFixed(2)}`;
}

function changeCheckoutQuantity(itemId, delta) {
    if (delta > 0) {
        addToCart(itemId);
    } else {
        removeFromCart(itemId);
    }

    const { totalItems } = getCartCalculations();
    if (totalItems === 0) {
        closeCheckoutModal();
        return;
    }
    renderCheckoutItems();
}

function closeCheckoutModal() {
    closePaymentQrModal();
    document.getElementById('checkoutModal').classList.add('hidden');
}

function selectPickupOption(option, btnElement) {
    state.selectedPickupTime = option;
    document.querySelectorAll('.pickup-btn').forEach(btn => {
        btn.classList.remove('active', 'border-orange-500', 'bg-orange-50', 'text-orange-800');
        btn.classList.add('border-slate-200', 'text-slate-700');
    });
    btnElement.classList.add('active', 'border-orange-500', 'bg-orange-50', 'text-orange-800');
    btnElement.classList.remove('border-slate-200', 'text-slate-700');
}

function handlePaymentChange(method) {
    state.selectedPaymentMethod = method;
    document.getElementById('upiPaymentAction').classList.toggle('hidden', method !== 'UPI_QR');
    resetUpiPaymentVerification();
}

function openPaymentQrModal() {
    if (state.selectedPaymentMethod !== 'UPI_QR') return;
    const { totalItems, totalPrice } = getCartCalculations();
    if (totalItems === 0) return;

    const qrContainer = document.getElementById('upiQrCode');
    qrContainer.replaceChildren();
    clearInterval(state.paymentQrTimerInterval);
    state.paymentQrTimerInterval = null;
    document.getElementById('paymentQrOrderItems').innerHTML = Object.entries(state.cart).map(([idStr, quantity]) => {
        const item = state.menuItems.find(menuItem => menuItem.id === Number(idStr));
        return item ? `<div class="flex justify-between gap-3"><span>${quantity}x ${item.name}</span><span>₹${(item.price * quantity).toFixed(2)}</span></div>` : '';
    }).join('');
    document.getElementById('paymentQrTotal').textContent = `₹${totalPrice.toFixed(2)}`;
    const status = document.getElementById('upiPaymentStatus');
    status.textContent = 'Scan this code using your UPI app to pay.';
    status.classList.remove('text-emerald-700');
    status.classList.add('text-slate-500');
    const countdown = document.getElementById('upiQrCountdown');
    countdown.classList.remove('text-emerald-700');
    countdown.classList.add('text-orange-700');
    const verifyButton = document.getElementById('verifyUpiPaymentBtn');
    verifyButton.disabled = false;
    verifyButton.textContent = 'Verify Payment';
    state.upiPaymentVerified = false;

    document.getElementById('upiPaymentModal').classList.remove('hidden');
    if (typeof QRCode !== 'function') {
        document.getElementById('upiPaymentStatus').textContent = 'QR generator could not load. Check your internet connection and try again.';
        qrContainer.textContent = 'QR unavailable';
        verifyButton.disabled = true;
        return;
    }

    const upiParams = new URLSearchParams({
        pa: 'suyograghav361@okhdfcbank',
        pn: 'Campus Bites',
        am: totalPrice.toFixed(2),
        cu: 'INR'
    });
    new QRCode(qrContainer, {
        text: `upi://pay?${upiParams.toString()}`,
        width: 220,
        height: 220,
        colorDark: '#0f172a',
        colorLight: '#ffffff',
        correctLevel: QRCode.CorrectLevel.H
    });
    setUpiAppButtonsDisabled(false);
    startPaymentQrCountdown();
}

function launchUpiApp(app) {
    if (state.upiPaymentVerified || state.paymentQrSecondsRemaining <= 0) return;

    if (!isMobileDevice()) {
        document.getElementById('upiPaymentStatus').textContent = 'Desktop detected. Scan the QR code above with your phone to pay.';
        return;
    }

    const { totalItems, totalPrice } = getCartCalculations();
    if (totalItems === 0) return;

    const upiParams = new URLSearchParams({
        pa: 'suyograghav361@okhdfcbank',
        pn: 'Campus Bites',
        am: totalPrice.toFixed(2),
        cu: 'INR'
    });
    const query = upiParams.toString();
    const deepLinks = {
        gpay: `tez://upi/pay?${query}`,
        phonepe: `phonepe://pay?${query}`,
        paytm: `paytmmp://pay?${query}`,
        bhim: `upi://pay?${query}`,
        any: `upi://pay?${query}`
    };
    const appNames = {
        gpay: 'Google Pay',
        phonepe: 'PhonePe',
        paytm: 'Paytm',
        bhim: 'BHIM',
        any: 'your UPI app'
    };

    openUpiIntentPrompt(appNames[app] || 'your UPI app');
    window.location.href = deepLinks[app] || deepLinks.any;
}

function isMobileDevice() {
    return navigator.userAgentData?.mobile === true || /Android|iPhone|iPad|iPod|IEMobile|Opera Mini/i.test(navigator.userAgent);
}

function openUpiIntentPrompt(appName) {
    const modal = document.getElementById('upiIntentPromptModal');
    const title = document.getElementById('upiIntentPromptTitle');
    const status = document.getElementById('upiIntentWaitStatus');
    const paidButton = document.getElementById('upiIntentPaidBtn');
    const spinner = document.getElementById('upiIntentSpinner');

    clearInterval(state.upiIntentTimerInterval);
    state.upiIntentSecondsRemaining = 120;
    title.textContent = `Opening ${appName}...`;
    status.textContent = 'Waiting for confirmation... 02:00';
    paidButton.disabled = false;
    paidButton.textContent = 'I Have Paid';
    spinner.classList.remove('is-complete');
    modal.classList.remove('hidden');
    state.upiIntentTimerInterval = setInterval(() => {
        if (state.upiPaymentVerified) return;
        state.upiIntentSecondsRemaining = Math.max(0, state.upiIntentSecondsRemaining - 1);
        const minutes = Math.floor(state.upiIntentSecondsRemaining / 60);
        const seconds = state.upiIntentSecondsRemaining % 60;
        if (state.upiIntentSecondsRemaining === 0) {
            clearInterval(state.upiIntentTimerInterval);
            state.upiIntentTimerInterval = null;
            status.textContent = 'Still waiting. Payment confirmation is simulated in this demo.';
            return;
        }
        status.textContent = `Waiting for confirmation... ${String(minutes).padStart(2, '0')}:${String(seconds).padStart(2, '0')}`;
    }, 1000);
}

function confirmUpiIntentPayment() {
    markUpiPaymentVerified();
    document.getElementById('upiIntentWaitStatus').textContent = 'Payment marked as paid (simulation). Return to checkout to place your order.';
    document.getElementById('upiIntentPaidBtn').textContent = 'Paid (Simulated)';
    document.getElementById('upiIntentPaidBtn').disabled = true;
    document.getElementById('upiIntentSpinner').classList.add('is-complete');
}

function closeUpiIntentPrompt() {
    clearInterval(state.upiIntentTimerInterval);
    state.upiIntentTimerInterval = null;
    document.getElementById('upiIntentPromptModal').classList.add('hidden');
}

function setUpiAppButtonsDisabled(disabled) {
    document.querySelectorAll('.upi-app-button').forEach(button => {
        button.disabled = disabled;
    });
}

function startPaymentQrCountdown() {
    clearInterval(state.paymentQrTimerInterval);
    state.paymentQrSecondsRemaining = 300;
    updatePaymentQrCountdown();
    state.paymentQrTimerInterval = setInterval(() => {
        state.paymentQrSecondsRemaining -= 1;
        updatePaymentQrCountdown();
        if (state.paymentQrSecondsRemaining <= 0) {
            clearInterval(state.paymentQrTimerInterval);
            state.paymentQrTimerInterval = null;
            document.getElementById('upiPaymentStatus').textContent = 'This QR expired. Close and generate a new one.';
            document.getElementById('verifyUpiPaymentBtn').disabled = true;
            setUpiAppButtonsDisabled(true);
        }
    }, 1000);
}

function updatePaymentQrCountdown() {
    const minutes = Math.floor(state.paymentQrSecondsRemaining / 60);
    const seconds = state.paymentQrSecondsRemaining % 60;
    document.getElementById('upiQrCountdown').textContent = `QR expires in ${String(minutes).padStart(2, '0')}:${String(seconds).padStart(2, '0')}`;
}

async function verifyUpiPayment() {
    if (state.paymentQrSecondsRemaining <= 0 || state.upiPaymentVerified) return;

    const verifyButton = document.getElementById('verifyUpiPaymentBtn');
    const status = document.getElementById('upiPaymentStatus');
    verifyButton.disabled = true;
    verifyButton.innerHTML = '<span class="inline-block w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin align-middle mr-2"></span>Verifying...';
    status.textContent = 'Checking payment...';
    await new Promise(resolve => setTimeout(resolve, 2000));

    if (state.paymentQrSecondsRemaining <= 0) {
        status.textContent = 'This QR expired before verification finished. Generate a new one.';
        verifyButton.textContent = 'QR Expired';
        return;
    }

    markUpiPaymentVerified();
}

function markUpiPaymentVerified() {
    state.upiPaymentVerified = true;
    clearInterval(state.paymentQrTimerInterval);
    state.paymentQrTimerInterval = null;
    clearInterval(state.upiIntentTimerInterval);
    state.upiIntentTimerInterval = null;
    const countdown = document.getElementById('upiQrCountdown');
    const status = document.getElementById('upiPaymentStatus');
    const verifyButton = document.getElementById('verifyUpiPaymentBtn');
    if (countdown) {
        countdown.textContent = 'Payment verified (simulated)';
        countdown.classList.replace('text-orange-700', 'text-emerald-700');
    }
    if (status) {
        status.textContent = 'Payment marked as paid (simulation). Continue to place your order.';
        status.classList.replace('text-slate-500', 'text-emerald-700');
    }
    if (verifyButton) {
        verifyButton.textContent = 'Paid (Simulated)';
        verifyButton.disabled = true;
    }
    setUpiAppButtonsDisabled(true);
    updateUpiPaymentAction();
}

function resetUpiPaymentVerification() {
    state.upiPaymentVerified = false;
    clearInterval(state.upiIntentTimerInterval);
    state.upiIntentTimerInterval = null;
    updateUpiPaymentAction();
    setUpiAppButtonsDisabled(false);
}

function updateUpiPaymentAction() {
    const button = document.getElementById('payViaQrBtn');
    if (!button) return;
    button.disabled = state.upiPaymentVerified;
    button.textContent = state.upiPaymentVerified ? 'Payment Verified (Simulated)' : 'Pay via QR';
    button.classList.toggle('opacity-60', state.upiPaymentVerified);
    button.classList.toggle('cursor-not-allowed', state.upiPaymentVerified);
}

function closePaymentQrModal() {
    clearInterval(state.paymentQrTimerInterval);
    state.paymentQrTimerInterval = null;
    closeUpiIntentPrompt();
    document.getElementById('upiPaymentModal').classList.add('hidden');
}

// ------------------------------------------------------------------------------
// PLACE ORDER SUBMISSION
// ------------------------------------------------------------------------------
async function submitOrder() {
    const { totalItems, totalPrice } = getCartCalculations();
    if (totalItems === 0) return;

    const customerName = document.getElementById('customerNameInput').value.trim();
    if (!customerName) {
        document.getElementById('customerNameInput').focus();
        alert('Enter your name before placing the order.');
        return;
    }

    if (state.selectedPaymentMethod === 'UPI_QR' && !state.upiPaymentVerified) {
        openPaymentQrModal();
        return;
    }

    const confirmBtn = document.getElementById('confirmOrderBtn');
    confirmBtn.disabled = true;
    confirmBtn.innerHTML = `
        <div class="w-5 h-5 border-2 border-white border-t-transparent rounded-full animate-spin"></div>
        <span>Broadcasting to Kitchen Display...</span>
    `;

    const payload = {
        customerName,
        customerPhone: document.getElementById('customerPhoneInput').value.trim() || null,
        paymentMethod: state.selectedPaymentMethod,
        pickupTimeOption: state.selectedPickupTime,
        specialInstructions: document.getElementById('specialNotesInput').value.trim() || null,
        items: Object.entries(state.cart).map(([idStr, qty]) => ({
            menuItemId: Number(idStr),
            quantity: qty
        }))
    };

    try {
        const res = await fetch('/api/orders', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(payload)
        });

        if (!res.ok) {
            const errData = await res.json();
            throw new Error(errData.message || 'Failed to create order');
        }

        const createdOrder = await res.json();

        const isCashPayment = state.selectedPaymentMethod === 'CASH_COUNTER';

        // Reset Cart
        state.cart = {};
        state.upiPaymentVerified = false;
        document.getElementById('customerNameInput').value = '';
        document.getElementById('customerPhoneInput').value = '';
        updateUpiPaymentAction();
        updateCartUI();
        renderMenuItems();
        closeCheckoutModal();

        // Save active order locally
        localStorage.setItem('smart_canteen_active_order', createdOrder.orderNumber);

        // Show the cash collection instructions before opening the live tracker.
        launchOrderTracker(createdOrder, !isCashPayment);
        if (isCashPayment) openCashOrderStatus(createdOrder, createdOrder.totalAmount);

    } catch (err) {
        alert('Order Error: ' + err.message);
    } finally {
        confirmBtn.disabled = false;
        confirmBtn.innerHTML = `<span>🔥 Confirm & Place Order</span>`;
    }
}

// ------------------------------------------------------------------------------
// LIVE ORDER PREPARATION COUNTDOWN & TRACKING ENGINE
// ------------------------------------------------------------------------------
function launchOrderTracker(order, showModal = true) {
    state.activeOrder = order;
    state.activeTrackingOrderNumber = order.orderNumber;

    document.getElementById('trackerTokenNumber').textContent = `#${order.orderNumber}`;
    document.getElementById('trackerCustomerName').textContent = order.customerPhone
        ? `Order for ${order.customerName} (${order.customerPhone})`
        : `Order for ${order.customerName}`;
    
    // Fill line items in tracker
    const itemsListEl = document.getElementById('trackerItemsList');
    if (order.items && order.items.length > 0) {
        itemsListEl.innerHTML = order.items.map(i => `
            <div class="flex items-center justify-between py-0.5">
                <span class="font-medium">${i.quantity}x ${i.itemName}</span>
                <span class="font-bold text-slate-900">₹${Number(i.subtotal).toFixed(2)}</span>
            </div>
        `).join('');
    } else {
        itemsListEl.innerHTML = `<div class="text-slate-400 italic">Fresh campus delicacies</div>`;
    }

    subscribeToActiveOrder();

    updateOrderTrackerView(order);
    updateActiveBanner(order);
    startTrackerCountdown();

    document.getElementById('trackerModal').classList.toggle('hidden', !showModal);
}

function subscribeToActiveOrder() {
    if (!state.stompClient || !state.stompClient.connected || !state.activeTrackingOrderNumber) return;
    if (state.orderSubscription) {
        state.orderSubscription.unsubscribe();
    }
    state.orderSubscription = state.stompClient.subscribe(
        `/topic/order/${state.activeTrackingOrderNumber}`,
        (message) => {
            const updated = JSON.parse(message.body);
            state.activeOrder = updated;
            updateOrderTrackerView(updated);
            updateActiveBanner(updated);
        }
    );
}

function openCashOrderStatus(order, totalAmount) {
    document.getElementById('cashOrderMessage').textContent =
        `Order Placed! Please pay ₹${Number(totalAmount).toFixed(2)} in cash at the canteen counter to collect your order.`;
    document.getElementById('cashOrderToken').textContent = `#${order.orderNumber}`;
    document.getElementById('cashOrderModal').classList.remove('hidden');
}

function openCashOrderTracker() {
    document.getElementById('cashOrderModal').classList.add('hidden');
    if (state.activeOrder) launchOrderTracker(state.activeOrder);
}

function closeCashOrderStatus() {
    document.getElementById('cashOrderModal').classList.add('hidden');
}

function closeTrackerModal() {
    document.getElementById('trackerModal').classList.add('hidden');
}

function reopenActiveTracker() {
    if (state.activeOrder) {
        launchOrderTracker(state.activeOrder);
    }
}

function startTrackerCountdown() {
    if (state.trackerTimerInterval) {
        clearInterval(state.trackerTimerInterval);
    }

    tickPreparationTimer();
    if (!state.activeOrder || ['READY', 'COMPLETED', 'CANCELLED'].includes(state.activeOrder.status)) return;
    state.trackerTimerInterval = setInterval(tickPreparationTimer, 1000);
}

function tickPreparationTimer() {
    if (!state.activeOrder) return;

    const order = state.activeOrder;
    const createdAtValue = order.createdAt ? Date.parse(order.createdAt) : NaN;
    const createdAt = Number.isFinite(createdAtValue) ? createdAtValue : null;
    const updatedAtValue = order.updatedAt ? Date.parse(order.updatedAt) : NaN;
    const prepStartedAt = order.status === 'PREPARING'
        ? (Number.isFinite(updatedAtValue) ? updatedAtValue : createdAt)
        : null;
    const now = Date.now();

    const totalPrepMinutes = Math.max(1, order.estimatedPrepMinutes || 10);
    const totalPrepSeconds = totalPrepMinutes * 60;
    const queuedSeconds = createdAt === null
        ? null
        : Math.max(0, Math.floor((now - createdAt) / 1000));
    const remainingSeconds = prepStartedAt === null
        ? 0
        : Math.max(0, Math.ceil((prepStartedAt + totalPrepSeconds * 1000 - now) / 1000));
    const elapsedSeconds = prepStartedAt === null
        ? totalPrepSeconds
        : Math.max(0, Math.floor((now - prepStartedAt) / 1000));

    // Format minutes & seconds
    const remMin = Math.floor(remainingSeconds / 60);
    const remSec = remainingSeconds % 60;
    const timeFormatted = `${String(remMin).padStart(2, '0')}:${String(remSec).padStart(2, '0')}`;

    // Estimated pickup time
    const pickupDate = prepStartedAt === null ? null : new Date(prepStartedAt + totalPrepSeconds * 1000);
    const pickupTimeStr = pickupDate
        ? pickupDate.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
        : '--:--';

    const timerEl = document.getElementById('trackerCountdownTimer');
    const clockEl = document.getElementById('trackerEstPickupClock');
    const progressEl = document.getElementById('trackerProgressBar');
    const percentEl = document.getElementById('trackerProgressPercent');
    const cookingStatusEl = document.getElementById('trackerCookingStatus');
    const bannerCountdownEl = document.getElementById('bannerCountdownBadge');
    const timerLabelEl = document.getElementById('trackerTimerLabel');

    if (timerLabelEl) {
        timerLabelEl.textContent = order.status === 'NEW'
            ? 'Time in Queue'
            : order.status === 'PREPARING' ? 'Est. Prep Countdown' : 'Order Status';
    }

    if (order.status === 'READY' || order.status === 'COMPLETED') {
        clearInterval(state.trackerTimerInterval);
        state.trackerTimerInterval = null;
        if (clockEl) clockEl.textContent = 'Ready for pickup';
        if (timerEl) timerEl.textContent = '00:00 (READY!)';
        if (progressEl) progressEl.style.width = '100%';
        if (percentEl) percentEl.textContent = '100% Ready for Pickup';
        if (cookingStatusEl) cookingStatusEl.textContent = '🔔 Hot & Ready at Counter 2';
        if (bannerCountdownEl) bannerCountdownEl.textContent = '🔔 READY!';
    } else if (order.status === 'PREPARING') {
        if (clockEl) clockEl.textContent = `Est. Ready ~ ${pickupTimeStr}`;
        const progressPct = Math.min(95, Math.max(15, Math.floor((elapsedSeconds / totalPrepSeconds) * 100)));
        if (timerEl) timerEl.textContent = timeFormatted;
        if (progressEl) progressEl.style.width = `${progressPct}%`;
        if (percentEl) percentEl.textContent = remainingSeconds === 0
            ? 'Estimated time elapsed'
            : `${progressPct}% Prepared`;
        if (cookingStatusEl) cookingStatusEl.textContent = remainingSeconds === 0
            ? '🍳 Still preparing — thanks for your patience!'
            : '🍳 The kitchen is preparing your order now!';
        if (bannerCountdownEl) bannerCountdownEl.textContent = remainingSeconds === 0
            ? '⚠️ DELAYED'
            : `⏳ ${timeFormatted}`;
    } else if (order.status === 'NEW') {
        const queuedMinutes = queuedSeconds === null ? 0 : Math.floor(queuedSeconds / 60);
        const queuedRemainder = queuedSeconds === null ? 0 : queuedSeconds % 60;
        const queueTimeFormatted = `${String(queuedMinutes).padStart(2, '0')}:${String(queuedRemainder).padStart(2, '0')}`;
        if (clockEl) clockEl.textContent = 'Waiting for kitchen';
        if (timerEl) timerEl.textContent = queuedSeconds === null ? '--:--' : queueTimeFormatted;
        if (progressEl) progressEl.style.width = '10%';
        if (percentEl) percentEl.textContent = '10% Queued at KDS';
        if (cookingStatusEl) cookingStatusEl.textContent = '📥 Waiting for kitchen to start';
        if (bannerCountdownEl) bannerCountdownEl.textContent = '📥 QUEUED';
    } else if (order.status === 'CANCELLED') {
        if (clockEl) clockEl.textContent = 'Order cancelled';
        if (timerEl) timerEl.textContent = 'CANCELLED';
        if (progressEl) progressEl.style.width = '0%';
        if (percentEl) percentEl.textContent = 'Order cancelled';
        if (cookingStatusEl) cookingStatusEl.textContent = 'The order was cancelled';
        if (bannerCountdownEl) bannerCountdownEl.textContent = 'CANCELLED';
    }
}

function updateActiveBanner(order) {
    const banner = document.getElementById('activeOrderBanner');
    const tokenText = document.getElementById('bannerTokenText');
    const statusText = document.getElementById('bannerStatusText');

    if (!order || order.status === 'COMPLETED' || order.status === 'CANCELLED') {
        banner.classList.add('hidden');
        localStorage.removeItem('smart_canteen_active_order');
        return;
    }

    banner.classList.remove('hidden');
    tokenText.textContent = `#${order.orderNumber}`;

    if (order.status === 'READY') {
        statusText.textContent = '🔔 Order is READY for pickup at Counter 2!';
    } else if (order.status === 'PREPARING') {
        statusText.textContent = '🔥 The kitchen is preparing your order fresh';
    } else {
        statusText.textContent = '📥 Order received & queued in kitchen';
    }
}

function updateOrderTrackerView(order) {
    const stepNew = document.getElementById('step-NEW');
    const stepPrep = document.getElementById('step-PREPARING');
    const stepReady = document.getElementById('step-READY');
    const smsBanner = document.getElementById('smsNotificationBanner');

    // Reset step styles
    [stepNew, stepPrep, stepReady].forEach(s => s.classList.add('opacity-40'));

    if (order.status === 'NEW') {
        stepNew.classList.remove('opacity-40');
        smsBanner.classList.add('hidden');
    } else if (order.status === 'PREPARING') {
        stepNew.classList.remove('opacity-40');
        stepPrep.classList.remove('opacity-40');
        const icon = stepPrep.querySelector('.step-icon');
        icon.classList.replace('bg-slate-200', 'bg-amber-500');
        icon.classList.add('text-white', 'shadow-md');
        smsBanner.classList.add('hidden');
    } else if (order.status === 'READY') {
        stepNew.classList.remove('opacity-40');
        stepPrep.classList.remove('opacity-40');
        stepReady.classList.remove('opacity-40');
        const icon = stepReady.querySelector('.step-icon');
        icon.classList.replace('bg-slate-200', 'bg-emerald-500');
        icon.classList.add('text-white', 'shadow-md');
        
        // Show simulated SMS Notification banner
        smsBanner.classList.remove('hidden');
        const recipientEl = document.getElementById('smsRecipientPhone');
        if (recipientEl && order.customerPhone) {
            recipientEl.textContent = order.customerPhone;
        }

        // Confetti Celebration!
        if (typeof confetti === 'function') {
            confetti({
                particleCount: 90,
                spread: 75,
                origin: { y: 0.6 }
            });
        }
    }

    tickPreparationTimer();
}

// ------------------------------------------------------------------------------
// TOKEN LOOKUP MODAL
// ------------------------------------------------------------------------------
function openTokenLookupModal() {
    document.getElementById('tokenSearchModal').classList.remove('hidden');
    document.getElementById('tokenSearchInput').focus();
}

function closeTokenLookupModal() {
    stopOrderQrScanner();
    document.getElementById('tokenSearchModal').classList.add('hidden');
}

async function startOrderQrScanner() {
    const panel = document.getElementById('orderQrScanner');
    const status = document.getElementById('orderQrStatus');
    const video = document.getElementById('orderQrVideo');
    panel.classList.remove('hidden');

    if (!('BarcodeDetector' in window)) {
        status.textContent = 'QR scanning is not supported in this browser. Enter the order token above instead.';
        return;
    }
    if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
        status.textContent = 'Camera access requires a secure connection. Enter the order token above instead.';
        return;
    }

    try {
        const detector = new BarcodeDetector({ formats: ['qr_code'] });
        state.qrScanStream = await navigator.mediaDevices.getUserMedia({
            video: { facingMode: { ideal: 'environment' } },
            audio: false
        });
        video.srcObject = state.qrScanStream;
        await video.play();
        status.textContent = 'Camera ready. Point it at an order QR code.';

        const scanFrame = async () => {
            if (!state.qrScanStream) return;
            if (video.readyState >= HTMLMediaElement.HAVE_CURRENT_DATA) {
                try {
                    const codes = await detector.detect(video);
                    if (codes.length) {
                        const token = codes[0].rawValue.toUpperCase().match(/ORD-[A-Z0-9-]+/);
                        if (token) {
                            document.getElementById('tokenSearchInput').value = token[0];
                            stopOrderQrScanner();
                            await fetchOrderByNumber(token[0], true);
                            return;
                        }
                        status.textContent = 'No order token found in this QR. Try an order QR or enter the token manually.';
                    }
                } catch (err) {
                    console.warn('Could not read QR code:', err);
                }
            }
            state.qrScanFrame = requestAnimationFrame(scanFrame);
        };
        state.qrScanFrame = requestAnimationFrame(scanFrame);
    } catch (err) {
        stopOrderQrScanner();
        status.textContent = err.name === 'NotAllowedError'
            ? 'Camera permission was denied. Enter the order token above instead.'
            : 'Could not start the camera. Enter the order token above instead.';
    }
}

function stopOrderQrScanner() {
    if (state.qrScanFrame) {
        cancelAnimationFrame(state.qrScanFrame);
        state.qrScanFrame = null;
    }
    if (state.qrScanStream) {
        state.qrScanStream.getTracks().forEach(track => track.stop());
        state.qrScanStream = null;
    }
    const video = document.getElementById('orderQrVideo');
    if (video) video.srcObject = null;
}

async function lookupOrderByToken() {
    let inputVal = document.getElementById('tokenSearchInput').value.trim().toUpperCase();
    if (!inputVal) return;

    if (!inputVal.startsWith('ORD-')) {
        if (!isNaN(inputVal)) {
            inputVal = 'ORD-' + inputVal;
        }
    }

    await fetchOrderByNumber(inputVal, true);
}

async function fetchOrderByNumber(orderNumber, showAlertOnFail = true) {
    try {
        const res = await fetch(`/api/orders/track/${orderNumber}`);
        if (!res.ok) throw new Error('Order not found with token: ' + orderNumber);
        
        const order = await res.json();
        closeTokenLookupModal();
        localStorage.setItem('smart_canteen_active_order', order.orderNumber);
        launchOrderTracker(order);
    } catch (err) {
        if (showAlertOnFail) {
            alert('⚠️ ' + err.message);
        }
    }
}

// ------------------------------------------------------------------------------
// FILTERS & SEARCH HANDLERS
// ------------------------------------------------------------------------------
function handleSearch(val) {
    state.searchQuery = val.trim();
    const clearBtn = document.getElementById('clearSearchBtn');
    if (state.searchQuery) {
        clearBtn.classList.remove('hidden');
    } else {
        clearBtn.classList.add('hidden');
    }
    renderMenuItems();
}

function clearSearch() {
    document.getElementById('searchInput').value = '';
    handleSearch('');
}

function filterCategory(cat) {
    state.currentCategory = cat;
    document.querySelectorAll('.cat-pill').forEach(pill => {
        if (pill.getAttribute('data-cat') === cat) {
            pill.classList.add('active', 'bg-orange-500', 'text-white', 'shadow-md', 'shadow-orange-500/25');
            pill.classList.remove('bg-white', 'border', 'border-slate-200', 'text-slate-700');
        } else {
            pill.classList.remove('active', 'bg-orange-500', 'text-white', 'shadow-md', 'shadow-orange-500/25');
            pill.classList.add('bg-white', 'border', 'border-slate-200', 'text-slate-700');
        }
    });
    renderMenuItems();
}

function filterDietary(filter) {
    state.dietaryFilter = filter;
    document.querySelectorAll('.dietary-filter-btn').forEach(button => {
        const isActive = button.getAttribute('onclick') === `filterDietary('${filter}')`;
        button.classList.toggle('active', isActive);
        button.setAttribute('aria-pressed', String(isActive));
    });
    renderMenuItems();
}

function toggleQuickPrepFilter() {
    state.quickPrepOnly = !state.quickPrepOnly;
    const btn = document.getElementById('quickPrepBtn');
    if (state.quickPrepOnly) {
        btn.classList.add('bg-amber-50', 'border-amber-500', 'text-amber-800');
    } else {
        btn.classList.remove('bg-amber-50', 'border-amber-500', 'text-amber-800');
    }
    renderMenuItems();
}
