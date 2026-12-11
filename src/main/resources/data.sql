-- ==============================================================================
-- SMART CANTEEN SEED DATA (AUTHENTIC INDIAN CUISINE & CAMPUS PROFILES)
-- ==============================================================================

-- Remove the retired per-batch expiry feature without changing aggregate stock.
DROP TABLE IF EXISTS inventory_batches;

-- 1. USERS
INSERT INTO users (id, name, email, phone, role, rfid_tag, created_at) VALUES
(1, 'Suyog Raghav', 'suyog.raghav@campus.edu', '+91 98765 43210', 'STUDENT', 'RFID-9842', CURRENT_TIMESTAMP),
(2, 'Priya Sharma', 'priya.s@campus.edu', '+91 98123 45678', 'STUDENT', 'RFID-7711', CURRENT_TIMESTAMP),
(3, 'Aarav Patel', 'aarav.p@campus.edu', '+91 98234 56789', 'STUDENT', 'RFID-3321', CURRENT_TIMESTAMP),
(4, 'Chef Ramesh Kumar', 'kitchen@campus.edu', '+91 98345 67890', 'STAFF', 'RFID-STAFF-1', CURRENT_TIMESTAMP),
(5, 'Vikram Singh (Owner)', 'admin@campus.edu', '+91 98999 00000', 'ADMIN', 'RFID-ADMIN-1', CURRENT_TIMESTAMP);

-- 2. WALLET (Prepaid RFID Campus Card Balances)
INSERT INTO wallet (id, user_id, balance, currency, last_recharge_date, updated_at) VALUES
(1, 1, 850.00, 'INR', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
(2, 2, 620.00, 'INR', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
(3, 3, 450.00, 'INR', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

-- 3. MENU ITEMS (Indian Dishes Across All Categories)
INSERT INTO menu_items (id, name, category, price, description, image_url, is_veg, is_available, prep_time_minutes, created_at) VALUES
-- Breakfast
(1, 'Crispy Masala Dosa & Sambar', 'BREAKFAST', 60.00, 'Golden crispy rice crepe filled with spicy mashed potato masala, served with fresh coconut chutney & hot sambar', 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=600&auto=format&fit=crop&q=80', TRUE, TRUE, 8, CURRENT_TIMESTAMP),
(2, 'Amritsari Chole Bhature (2 Pcs)', 'BREAKFAST', 80.00, 'Puffy golden deep-fried bhature served with rich spiced Punjabi chickpea gravy, pickled onions and green chili', 'https://images.unsplash.com/photo-1676976197340-be65999b7516?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8Y2hvbGUlMjBrdWxjaGV8ZW58MHx8MHx8fDA%3D', TRUE, TRUE, 10, CURRENT_TIMESTAMP),
(3, 'Indori Poha with Sev & Peanuts', 'BREAKFAST', 40.00, 'Steamed flattened rice tempered with mustard seeds, curry leaves, turmeric, crunchy roasted peanuts & ratlami sev', 'https://images.unsplash.com/photo-1789991184412-c29c9dfa2b39?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8cG9oYXxlbnwwfHwwfHx8MA%3D%3D', TRUE, TRUE, 5, CURRENT_TIMESTAMP),
(4, 'Steamed Idli & Medu Vada Combo', 'BREAKFAST', 55.00, 'Two soft steamed rice idlis and one crispy golden medu vada served with piping hot dal sambar & coconut dip', 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=600&auto=format&fit=crop&q=80', TRUE, TRUE, 6, CURRENT_TIMESTAMP),
(5, 'Aloo Pyaaz Paratha with Makhan', 'BREAKFAST', 70.00, 'Two tawa-toasted whole wheat parathas stuffed with spicy mashed potato & onion, served with fresh curd & white butter', 'https://images.unsplash.com/photo-1671756584099-1bc436730068?q=80&w=735&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', TRUE, TRUE, 9, CURRENT_TIMESTAMP),

-- Snacks
(6, 'Delhi Style Samosa Chaat (2 Pcs)', 'SNACKS', 50.00, 'Crispy golden samosas crushed and layered with spiced chole, sweet tamarind saunth, spicy mint chutney, curd & sev', 'https://images.unsplash.com/photo-1601050690597-df0568f70950?w=600&auto=format&fit=crop&q=80', TRUE, TRUE, 6, CURRENT_TIMESTAMP),
(7, 'Mumbai Special Pav Bhaji', 'SNACKS', 85.00, 'Butter-toasted soft pavs served with thick spiced mashed mixed vegetable curry, diced onions and lemon wedge', 'https://images.unsplash.com/photo-1606491956689-2ea866880c84?w=600&auto=format&fit=crop&q=80', TRUE, TRUE, 8, CURRENT_TIMESTAMP),
(8, 'Tandoori Paneer Tikka Sandwich', 'SNACKS', 75.00, 'Marinated char-grilled cottage cheese cubes, bell peppers, mozzarella and spicy mint chutney in toasted jumbo bread', 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?w=600&auto=format&fit=crop&q=80', TRUE, TRUE, 7, CURRENT_TIMESTAMP),
(9, 'Mumbai Vada Pav (2 Pcs)', 'SNACKS', 45.00, 'Spiced batata vada in toasted pav with dry red garlic-peanut chutney, sweet saunth & salted fried green chili', 'https://images.unsplash.com/photo-1769030905851-c0e0a4fe5c51?q=80&w=726&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', TRUE, TRUE, 4, CURRENT_TIMESTAMP),
(10, 'Crispy Onion & Corn Pakoda', 'SNACKS', 50.00, 'Crispy golden gram flour fritters tossed with sliced onions, sweet corn and ajwain, served with coriander chutney', 'https://images.unsplash.com/photo-1708782340354-f77e721d1ef8?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8N3x8Y3Jpc3B5JTIwb25pb24lMjBhbmQlMjBjb3JuJTIwcGFrb2RhfGVufDB8fDB8fHww', TRUE, TRUE, 6, CURRENT_TIMESTAMP),
(11, 'Chicken Tikka Kathi Roll', 'SNACKS', 110.00, 'Charcoal roasted juicy chicken tikka rolled in flaky butter paratha with mint mayonnaise, onions & chaat masala', 'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?w=600&auto=format&fit=crop&q=80', FALSE, TRUE, 10, CURRENT_TIMESTAMP),

-- Drinks
(12, 'Special Kulhad Masala Chai', 'DRINKS', 25.00, 'Slow-simmered Assam black tea brewed with crushed ginger, green cardamom, cloves, cinnamon and farm milk in earthen kulhad', 'https://images.unsplash.com/photo-1576092768241-dec231879fc3?w=600&auto=format&fit=crop&q=80', TRUE, TRUE, 3, CURRENT_TIMESTAMP),
(13, 'Punjabi Kesar Pista Lassi', 'DRINKS', 50.00, 'Thick creamy churned sweet curd garnished with malai, Kashmiri saffron strands, cardamom & crushed pistachios', 'https://images.unsplash.com/photo-1755090154797-2f1cbcc0c2a8?q=80&w=1074&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D', TRUE, TRUE, 3, CURRENT_TIMESTAMP),
(14, 'South Indian Filter Coffee', 'DRINKS', 30.00, 'Aromatic dark roast chicory coffee decoction frothed with boiling whole milk, served piping hot', 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=600&auto=format&fit=crop&q=80', TRUE, TRUE, 2, CURRENT_TIMESTAMP),
(15, 'Fresh Alphonso Mango Lassi', 'DRINKS', 55.00, 'Sweet Alphonso mango pulp whipped with rich greek yogurt, honey and crushed ice', 'https://images.unsplash.com/photo-1505252585461-04db1eb84625?w=600&auto=format&fit=crop&q=80', TRUE, TRUE, 3, CURRENT_TIMESTAMP),
(16, 'Spiced Masala Nimbu Shikanji', 'DRINKS', 35.00, 'Chilled fresh lemon juice infused with roasted cumin seeds, black salt, fresh mint leaves & sparkling soda', 'https://images.unsplash.com/photo-1551024709-8f23befc6f87?w=600&auto=format&fit=crop&q=80', TRUE, TRUE, 2, CURRENT_TIMESTAMP),
(17, 'Chilled Badam Kesar Milk', 'DRINKS', 60.00, 'Thick creamy milk simmered with crushed almonds, saffron strands, cardamom and pistachio flakes', 'https://images.unsplash.com/photo-1616429266184-7455498d96db?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8Y2hpbGxlZCUyMGJhZGFtJTIwa2VzYXIlMjBtaWxrfGVufDB8fDB8fHww', TRUE, TRUE, 2, CURRENT_TIMESTAMP),

-- Meals
(18, 'Royal Shahi Paneer Rice Bowl', 'MEALS', 130.00, 'Tender cottage cheese cubes simmered in velvety cashew tomato makhani gravy, served with fragrant jeera basmati rice', 'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?w=600&auto=format&fit=crop&q=80', TRUE, TRUE, 10, CURRENT_TIMESTAMP),
(19, 'Hyderabadi Veg Dum Biryani', 'MEALS', 120.00, 'Fragrant long-grain basmati rice cooked on dum with marinated vegetables, mint, saffron, brown onions & boondi raita', 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=600&auto=format&fit=crop&q=80', TRUE, TRUE, 12, CURRENT_TIMESTAMP),
(20, 'Dal Makhani & Jeera Rice Combo', 'MEALS', 110.00, 'Overnight slow-cooked black lentils in creamy butter gravy served with cumin rice, salad & roasted papad', 'https://plus.unsplash.com/premium_photo-1700752343809-6dc1517295df?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8ZGFsJTIwbWFraGFuaXxlbnwwfHwwfHx8MA%3D%3D', TRUE, TRUE, 8, CURRENT_TIMESTAMP),
(21, 'Punjabi Rajma Chawal Deluxe', 'MEALS', 95.00, 'Homestyle slow-simmered Kashmiri red kidney beans in rich tomato onion masala over fluffy steamed basmati rice', 'https://plus.unsplash.com/premium_photo-1694141252026-3df1de888a21?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8cHVuamFiaSUyMHJham1hJTIwY2hhd2FsfGVufDB8fDB8fHww', TRUE, TRUE, 7, CURRENT_TIMESTAMP),
(22, 'Butter Chicken with Jeera Rice', 'MEALS', 150.00, 'Succulent tandoori chicken tikka pieces in rich creamy tomato butter gravy paired with aromatic basmati rice', 'https://images.unsplash.com/photo-1705174427925-744646e72117?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NHx8YnV0dGVyJTIwY2hpY2tlbnxlbnwwfHwwfHx8MA%3D%3D', FALSE, TRUE, 12, CURRENT_TIMESTAMP),
(23, 'Hot Gulab Jamun with Rabri (2 Pcs)', 'MEALS', 60.00, 'Soft melt-in-mouth golden khoya dumplings served warm with chilled thick rabri and rose cardamom sugar syrup', 'https://images.unsplash.com/photo-1681476747916-8a8fc7e2001e?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8M3x8Z3VsYWIlMjBqYW11biUyMHdpdGglMjByYWJyaXxlbnwwfHwwfHx8MA%3D%3D', TRUE, TRUE, 3, CURRENT_TIMESTAMP);

-- Add breakfast non-veg choices on both fresh and persistent database installs.
INSERT INTO menu_items (id, name, category, price, description, image_url, is_veg, is_available, prep_time_minutes, created_at)
SELECT (SELECT COALESCE(MAX(id), 0) + 1 FROM menu_items), 'Anda Bhurji Pav', 'BREAKFAST', 75.00, 'Spicy Indian-style scrambled eggs with onion, tomato and green chilli, served with butter-toasted pav', 'https://images.unsplash.com/photo-1563690449029-d6e1b8d6003d?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8M3x8aW5kaWFuJTIwc2NyYW1ibGVkJTIwZWdnc3xlbnwwfHwwfHx8MA%3D%3Dt', FALSE, TRUE, 7, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM menu_items WHERE name = 'Anda Bhurji Pav');

INSERT INTO menu_items (id, name, category, price, description, image_url, is_veg, is_available, prep_time_minutes, created_at)
SELECT (SELECT COALESCE(MAX(id), 0) + 1 FROM menu_items), 'Masala Omelette & Toast', 'BREAKFAST', 65.00, 'Fluffy two-egg omelette with onion, tomato, coriander and green chilli, served with toasted bread', 'https://images.unsplash.com/photo-1525351484163-7529414344d8?w=600&auto=format&fit=crop&q=80', FALSE, TRUE, 6, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM menu_items WHERE name = 'Masala Omelette & Toast');

INSERT INTO menu_items (id, name, category, price, description, image_url, is_veg, is_available, prep_time_minutes, created_at)
SELECT (SELECT COALESCE(MAX(id), 0) + 1 FROM menu_items), 'Egg Paratha Roll', 'BREAKFAST', 85.00, 'Flaky tawa paratha wrapped around a seasoned egg omelette with sliced onions and mint chutney', 'https://plus.unsplash.com/premium_photo-1663855532098-0b71ad21f6e7?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8ZWdnJTIwcGFyYXRoYSUyMHJvbGx8ZW58MHx8MHx8fDA%3D', FALSE, TRUE, 8, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM menu_items WHERE name = 'Egg Paratha Roll');

INSERT INTO menu_items (id, name, category, price, description, image_url, is_veg, is_available, prep_time_minutes, created_at)
SELECT (SELECT COALESCE(MAX(id), 0) + 1 FROM menu_items), 'Chicken Keema Paratha', 'BREAKFAST', 120.00, 'Tawa-toasted whole-wheat paratha stuffed with aromatic spiced minced chicken, served with curd', 'https://imgs.search.brave.com/lBgWzgJvMwxjR1Fc9fcRuOc28tQyWeXDON6qICMrGRQ/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9pbWFn/ZXMuaGVyemluZGFn/aS5pbmZvL2ltYWdl/LzIwMjQvQXByL0No/aWNrZW4tS2VlbWEt/UGFyYXRoYS5qcGc', FALSE, TRUE, 12, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM menu_items WHERE name = 'Chicken Keema Paratha');

INSERT INTO menu_items (id, name, category, price, description, image_url, is_veg, is_available, prep_time_minutes, created_at)
SELECT (SELECT COALESCE(MAX(id), 0) + 1 FROM menu_items), 'Chicken Keema Pav', 'BREAKFAST', 110.00, 'Mumbai-style spicy minced chicken topped with fresh coriander and served with butter-toasted pav', 'https://imgs.search.brave.com/kxe20j5-IhTLvXpH_KUH6eDPzsy75Fw7hM99MtsAt-4/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly90aHVt/YnMuZHJlYW1zdGlt/ZS5jb20vYi9pbmRp/YW4tY2hpY2tlbi1r/ZWVtYS1wYXYtYnV0/dGVyZWQtYnJlYWQt/cm9sbHMtc3BpY3kt/a2hlZW1hLXNlcnZl/ZC10b3BwZWQtYnV0/dGVyLWZyZXNoLWNv/cmlhbmRlci1vbmlv/bi1yaW5ncy1wb3B1/bGFyLTQ0MzQyNDI5/MS5qcGc', FALSE, TRUE, 10, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM menu_items WHERE name = 'Chicken Keema Pav');

-- Keep breakfast dish photos in sync with existing persistent database rows.
UPDATE menu_items SET image_url = 'https://images.unsplash.com/photo-1563690449029-d6e1b8d6003d?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8M3x8aW5kaWFuJTIwc2NyYW1ibGVkJTIwZWdnc3xlbnwwfHwwfHx8MA%3D%3Dt' WHERE name = 'Anda Bhurji Pav';
UPDATE menu_items SET image_url = 'https://images.unsplash.com/photo-1525351484163-7529414344d8?w=600&auto=format&fit=crop&q=80' WHERE name = 'Masala Omelette & Toast';
UPDATE menu_items SET image_url = 'https://plus.unsplash.com/premium_photo-1663855532098-0b71ad21f6e7?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8ZWdnJTIwcGFyYXRoYSUyMHJvbGx8ZW58MHx8MHx8fDA%3D' WHERE name = 'Egg Paratha Roll';
UPDATE menu_items SET image_url = 'https://imgs.search.brave.com/lBgWzgJvMwxjR1Fc9fcRuOc28tQyWeXDON6qICMrGRQ/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9pbWFn/ZXMuaGVyemluZGFn/aS5pbmZvL2ltYWdl/LzIwMjQvQXByL0No/aWNrZW4tS2VlbWEtUGFyYXRoYS5qcGc' WHERE name = 'Chicken Keema Paratha';
UPDATE menu_items SET description = 'Mumbai-style spiced minced chicken topped with fresh coriander and served with butter-toasted pav', image_url = 'https://imgs.search.brave.com/O4aE6wYt62TJNQDAsh_1UDaaNKlRVWOa5c5-f6WF1uQ/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly90aHVt/YnMuZHJlYW1zdGlt/ZS5jb20vYi9pbmRp/YW4tY2hpY2tlbi1r/ZWVtYS1wYXYtYnV0/dGVyZWQtYnJlYWQtcm9sbHMtc3BpY3kt/a2hlZW1hLXNlcnZlZC10b3BwZWQtYnV0dGVyLWZyZXNoLWNv/cmlhbmRlci1vbmlv/bi1yaW5ncy1wb3B1/bGFyLTQ0MzQyNDI2MS5qcGc' WHERE name = 'Chicken Keema Pav';

-- Keep corrected menu photos in sync with persistent databases on startup.
UPDATE menu_items SET image_url = 'https://images.unsplash.com/photo-1676976197340-be65999b7516?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8Y2hvbGUlMjBrdWxjaGV8ZW58MHx8MHx8fDA%3D' WHERE id = 2;
UPDATE menu_items SET image_url = 'https://images.unsplash.com/photo-1789991184412-c29c9dfa2b39?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8cG9oYXxlbnwwfHwwfHx8MA%3D%3D' WHERE id = 3;
UPDATE menu_items SET image_url = 'https://images.unsplash.com/photo-1769030905851-c0e0a4fe5c51?q=80&w=726&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D' WHERE id = 9;
UPDATE menu_items SET image_url = 'https://images.unsplash.com/photo-1708782340354-f77e721d1ef8?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8N3x8Y3Jpc3B5JTIwb25pb24lMjBhbmQlMjBjb3JuJTIwcGFrb2RhfGVufDB8fDB8fHww' WHERE id = 10;
UPDATE menu_items SET image_url = 'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?w=600&auto=format&fit=crop&q=80' WHERE id = 11;
UPDATE menu_items SET image_url = 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=600&auto=format&fit=crop&q=80' WHERE id = 14;
UPDATE menu_items SET image_url = 'https://images.unsplash.com/photo-1616429266184-7455498d96db?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8Y2hpbGxlZCUyMGJhZGFtJTIwa2VzYXIlMjBtaWxrfGVufDB8fDB8fHww' WHERE id = 17;
UPDATE menu_items SET image_url = 'https://plus.unsplash.com/premium_photo-1700752343809-6dc1517295df?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8ZGFsJTIwbWFraGFuaXxlbnwwfHwwfHx8MA%3D%3D' WHERE id = 20;
UPDATE menu_items SET image_url = 'https://plus.unsplash.com/premium_photo-1694141252026-3df1de888a21?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8cHVuamFiaSUyMHJham1hJTIwY2hhd2FsfGVufDB8fDB8fHww' WHERE id = 21;
UPDATE menu_items SET image_url = 'https://images.unsplash.com/photo-1705174427925-744646e72117?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NHx8YnV0dGVyJTIwY2hpY2tlbnxlbnwwfHwwfHx8MA%3D%3D' WHERE id = 22;
UPDATE menu_items SET image_url = 'https://images.unsplash.com/photo-1681476747916-8a8fc7e2001e?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8M3x8Z3VsYWIlMjBqYW11biUyMHdpdGglMjByYWJyaXxlbnwwfHwwfHx8MA%3D%3D' WHERE id = 23;

-- 4. INVENTORY / RAW INGREDIENTS
INSERT INTO inventory (id, ingredient_name, current_stock, unit, minimum_threshold, unit_cost, last_restocked_at) VALUES
(1, 'Amul Salted Butter & Cream', 14.0, 'kg', 5.0, 480.00, CURRENT_TIMESTAMP),
(2, 'Fresh Malai Paneer', 9.5, 'kg', 5.0, 320.00, CURRENT_TIMESTAMP),
(3, 'Basmati Long Grain Rice', 35.0, 'kg', 10.0, 95.00, CURRENT_TIMESTAMP),
(4, 'Assam CTC Chai Leaves', 20.0, 'kg', 4.0, 320.00, CURRENT_TIMESTAMP),
(5, 'Potatoes & Onions (Aloo-Pyaaz)', 35.0, 'kg', 15.0, 35.00, CURRENT_TIMESTAMP),
(6, 'Kabuli Chana (Chickpeas)', 18.0, 'kg', 6.0, 110.00, CURRENT_TIMESTAMP),
(7, 'Fresh Pav Bread Buns', 64.0, 'pcs', 24.0, 5.00, CURRENT_TIMESTAMP),
(8, 'Dosa & Idli Rice Batter', 12.0, 'kg', 5.0, 60.00, CURRENT_TIMESTAMP),
(9, 'Amul Taaza Whole Milk', 30.0, 'Liters', 10.0, 54.00, CURRENT_TIMESTAMP),
(10, 'Garam Masala & Indian Spices Mix', 8.0, 'kg', 4.0, 450.00, CURRENT_TIMESTAMP);

INSERT INTO inventory (id, ingredient_name, current_stock, unit, minimum_threshold, unit_cost, last_restocked_at)
SELECT (SELECT COALESCE(MAX(id), 0) FROM inventory) + ROW_NUMBER() OVER (ORDER BY seed.ingredient_name),
       seed.ingredient_name, seed.current_stock, seed.unit, seed.minimum_threshold, seed.unit_cost, CURRENT_TIMESTAMP
FROM (
    SELECT 'Whole Wheat Flour' AS ingredient_name, 25.00 AS current_stock, 'kg' AS unit, 5.00 AS minimum_threshold, 55.00 AS unit_cost
    UNION ALL SELECT 'Cooking Oil', 30.00, 'Liters', 8.00, 140.00
    UNION ALL SELECT 'Fresh Tomatoes', 18.00, 'kg', 5.00, 40.00
    UNION ALL SELECT 'Fresh Chicken', 18.00, 'kg', 5.00, 260.00
    UNION ALL SELECT 'Fresh Curd', 16.00, 'kg', 5.00, 80.00
    UNION ALL SELECT 'Granulated Sugar', 18.00, 'kg', 5.00, 45.00
    UNION ALL SELECT 'Eggs', 120.00, 'pcs', 24.00, 7.00
    UNION ALL SELECT 'Bread Slices', 120.00, 'pcs', 24.00, 2.00
    UNION ALL SELECT 'Poha', 15.00, 'kg', 4.00, 50.00
    UNION ALL SELECT 'Mixed Lentils', 16.00, 'kg', 4.00, 120.00
    UNION ALL SELECT 'Besan', 12.00, 'kg', 3.00, 75.00
    UNION ALL SELECT 'Sweet Corn', 12.00, 'kg', 3.00, 90.00
    UNION ALL SELECT 'Coffee Powder', 5.00, 'kg', 1.00, 520.00
    UNION ALL SELECT 'Lemons', 100.00, 'pcs', 20.00, 4.00
    UNION ALL SELECT 'Mint Leaves', 3.00, 'kg', 0.75, 180.00
    UNION ALL SELECT 'Soda Water', 20.00, 'Liters', 5.00, 35.00
    UNION ALL SELECT 'Almonds', 4.00, 'kg', 1.00, 850.00
    UNION ALL SELECT 'Mango Pulp', 12.00, 'kg', 3.00, 180.00
    UNION ALL SELECT 'Pistachios', 2.00, 'kg', 0.50, 1200.00
    UNION ALL SELECT 'Kidney Beans', 12.00, 'kg', 3.00, 130.00
    UNION ALL SELECT 'Mixed Vegetables', 18.00, 'kg', 5.00, 90.00
    UNION ALL SELECT 'Khoya', 8.00, 'kg', 2.00, 300.00
    UNION ALL SELECT 'Peanuts', 6.00, 'kg', 1.50, 160.00
) seed
WHERE NOT EXISTS (
    SELECT 1 FROM inventory existing WHERE existing.ingredient_name = seed.ingredient_name
);

-- 5. INITIAL KITCHEN ORDERS (To immediately showcase live KDS functionality)
INSERT INTO orders (id, order_number, user_id, customer_name, customer_phone, total_amount, status, payment_method, pickup_time_option, estimated_pickup_time, estimated_prep_minutes, special_instructions, created_at, updated_at) VALUES
(1, 'ORD-101', 1, 'Suyog Raghav', '+91 98765 43210', 85.00, 'NEW', 'WALLET_RFID', 'ASAP (10-15m)', CURRENT_TIMESTAMP, 8, 'Extra coconut chutney with Dosa', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
(2, 'ORD-102', 2, 'Priya Sharma', '+91 98123 45678', 135.00, 'PREPARING', 'UPI_QR', 'In 25 mins', CURRENT_TIMESTAMP, 8, 'Extra butter on Pav Bhaji', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
(3, 'ORD-103', 3, 'Aarav Patel', '+91 98234 56789', 190.00, 'READY', 'WALLET_RFID', 'ASAP (10-15m)', CURRENT_TIMESTAMP, 10, 'Served with extra mint raita', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

-- 6. ORDER LINE ITEMS
INSERT INTO order_items (id, order_id, menu_item_id, item_name, unit_price, quantity, subtotal) VALUES
-- Order 101 (Suyog Raghav): Masala Dosa + Kulhad Chai
(1, 1, 1, 'Crispy Masala Dosa & Sambar', 60.00, 1, 60.00),
(2, 1, 12, 'Special Kulhad Masala Chai', 25.00, 1, 25.00),
-- Order 102 (Priya Sharma): Pav Bhaji + Punjabi Lassi
(3, 2, 7, 'Mumbai Special Pav Bhaji', 85.00, 1, 85.00),
(4, 2, 13, 'Punjabi Kesar Pista Lassi', 50.00, 1, 50.00),
-- Order 103 (Aarav Patel): Shahi Paneer Rice Bowl + Gulab Jamun
(5, 3, 18, 'Royal Shahi Paneer Rice Bowl', 130.00, 1, 130.00),
(6, 3, 23, 'Hot Gulab Jamun with Rabri (2 Pcs)', 60.00, 1, 60.00);

-- 7. NOTIFICATION LOGS
INSERT INTO notification_logs (id, order_id, phone, recipient_name, message, type, status, sent_at) VALUES
(1, 3, '+91 98234 56789', 'Aarav Patel', '🔔 Canteen Alert: Your Order #ORD-103 is freshly prepared and READY for pickup at Counter 2! Please present your Token.', 'SMS', 'SENT', CURRENT_TIMESTAMP);

-- Convert only the original demo warning values; never reset stock that has since been changed.
UPDATE inventory SET current_stock = 20.00
WHERE ingredient_name = 'Assam CTC Chai Leaves' AND current_stock = 2.00 AND minimum_threshold = 4.00
  AND NOT EXISTS (SELECT 1 FROM app_data_migrations WHERE migration_key = 'realistic-inventory-seed-v1');
UPDATE inventory SET current_stock = 35.00
WHERE ingredient_name = 'Potatoes & Onions (Aloo-Pyaaz)' AND current_stock = 4.50 AND minimum_threshold = 15.00
  AND NOT EXISTS (SELECT 1 FROM app_data_migrations WHERE migration_key = 'realistic-inventory-seed-v1');
UPDATE inventory SET current_stock = 30.00
WHERE ingredient_name = 'Amul Taaza Whole Milk' AND current_stock = 3.50 AND minimum_threshold = 10.00
  AND NOT EXISTS (SELECT 1 FROM app_data_migrations WHERE migration_key = 'realistic-inventory-seed-v1');
UPDATE inventory SET current_stock = 8.00
WHERE ingredient_name = 'Garam Masala & Indian Spices Mix' AND current_stock = 2.50 AND minimum_threshold = 4.00
  AND NOT EXISTS (SELECT 1 FROM app_data_migrations WHERE migration_key = 'realistic-inventory-seed-v1');
INSERT INTO app_data_migrations (migration_key)
SELECT 'realistic-inventory-seed-v1'
WHERE NOT EXISTS (
    SELECT 1 FROM app_data_migrations WHERE migration_key = 'realistic-inventory-seed-v1'
);

-- Ingredient quantities are per one menu serving and use the inventory item's unit.
INSERT INTO menu_item_ingredients (menu_item_id, inventory_id, quantity_used)
SELECT menu_item.id, inventory_item.id, recipe.quantity_used
FROM (
    SELECT 'Crispy Masala Dosa & Sambar' AS menu_name, 'Dosa & Idli Rice Batter' AS ingredient_name, 0.25 AS quantity_used
    UNION ALL SELECT 'Crispy Masala Dosa & Sambar', 'Potatoes & Onions (Aloo-Pyaaz)', 0.12
    UNION ALL SELECT 'Crispy Masala Dosa & Sambar', 'Amul Salted Butter & Cream', 0.01
    UNION ALL SELECT 'Crispy Masala Dosa & Sambar', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Amritsari Chole Bhature (2 Pcs)', 'Kabuli Chana (Chickpeas)', 0.12
    UNION ALL SELECT 'Amritsari Chole Bhature (2 Pcs)', 'Whole Wheat Flour', 0.18
    UNION ALL SELECT 'Amritsari Chole Bhature (2 Pcs)', 'Cooking Oil', 0.05
    UNION ALL SELECT 'Amritsari Chole Bhature (2 Pcs)', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Indori Poha with Sev & Peanuts', 'Poha', 0.15
    UNION ALL SELECT 'Indori Poha with Sev & Peanuts', 'Potatoes & Onions (Aloo-Pyaaz)', 0.04
    UNION ALL SELECT 'Indori Poha with Sev & Peanuts', 'Peanuts', 0.01
    UNION ALL SELECT 'Indori Poha with Sev & Peanuts', 'Cooking Oil', 0.01
    UNION ALL SELECT 'Indori Poha with Sev & Peanuts', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Steamed Idli & Medu Vada Combo', 'Dosa & Idli Rice Batter', 0.30
    UNION ALL SELECT 'Steamed Idli & Medu Vada Combo', 'Mixed Lentils', 0.03
    UNION ALL SELECT 'Steamed Idli & Medu Vada Combo', 'Cooking Oil', 0.04
    UNION ALL SELECT 'Aloo Pyaaz Paratha with Makhan', 'Whole Wheat Flour', 0.18
    UNION ALL SELECT 'Aloo Pyaaz Paratha with Makhan', 'Potatoes & Onions (Aloo-Pyaaz)', 0.12
    UNION ALL SELECT 'Aloo Pyaaz Paratha with Makhan', 'Amul Salted Butter & Cream', 0.02
    UNION ALL SELECT 'Aloo Pyaaz Paratha with Makhan', 'Fresh Curd', 0.05
    UNION ALL SELECT 'Delhi Style Samosa Chaat (2 Pcs)', 'Kabuli Chana (Chickpeas)', 0.08
    UNION ALL SELECT 'Delhi Style Samosa Chaat (2 Pcs)', 'Potatoes & Onions (Aloo-Pyaaz)', 0.10
    UNION ALL SELECT 'Delhi Style Samosa Chaat (2 Pcs)', 'Besan', 0.02
    UNION ALL SELECT 'Delhi Style Samosa Chaat (2 Pcs)', 'Cooking Oil', 0.03
    UNION ALL SELECT 'Delhi Style Samosa Chaat (2 Pcs)', 'Fresh Curd', 0.04
    UNION ALL SELECT 'Mumbai Special Pav Bhaji', 'Fresh Pav Bread Buns', 2.00
    UNION ALL SELECT 'Mumbai Special Pav Bhaji', 'Potatoes & Onions (Aloo-Pyaaz)', 0.20
    UNION ALL SELECT 'Mumbai Special Pav Bhaji', 'Mixed Vegetables', 0.10
    UNION ALL SELECT 'Mumbai Special Pav Bhaji', 'Fresh Tomatoes', 0.05
    UNION ALL SELECT 'Mumbai Special Pav Bhaji', 'Amul Salted Butter & Cream', 0.03
    UNION ALL SELECT 'Mumbai Special Pav Bhaji', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Tandoori Paneer Tikka Sandwich', 'Fresh Malai Paneer', 0.10
    UNION ALL SELECT 'Tandoori Paneer Tikka Sandwich', 'Bread Slices', 2.00
    UNION ALL SELECT 'Tandoori Paneer Tikka Sandwich', 'Fresh Curd', 0.03
    UNION ALL SELECT 'Tandoori Paneer Tikka Sandwich', 'Amul Salted Butter & Cream', 0.01
    UNION ALL SELECT 'Tandoori Paneer Tikka Sandwich', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Mumbai Vada Pav (2 Pcs)', 'Fresh Pav Bread Buns', 2.00
    UNION ALL SELECT 'Mumbai Vada Pav (2 Pcs)', 'Potatoes & Onions (Aloo-Pyaaz)', 0.12
    UNION ALL SELECT 'Mumbai Vada Pav (2 Pcs)', 'Cooking Oil', 0.03
    UNION ALL SELECT 'Mumbai Vada Pav (2 Pcs)', 'Peanuts', 0.01
    UNION ALL SELECT 'Mumbai Vada Pav (2 Pcs)', 'Besan', 0.03
    UNION ALL SELECT 'Crispy Onion & Corn Pakoda', 'Potatoes & Onions (Aloo-Pyaaz)', 0.10
    UNION ALL SELECT 'Crispy Onion & Corn Pakoda', 'Sweet Corn', 0.04
    UNION ALL SELECT 'Crispy Onion & Corn Pakoda', 'Besan', 0.08
    UNION ALL SELECT 'Crispy Onion & Corn Pakoda', 'Cooking Oil', 0.04
    UNION ALL SELECT 'Crispy Onion & Corn Pakoda', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Chicken Tikka Kathi Roll', 'Fresh Chicken', 0.15
    UNION ALL SELECT 'Chicken Tikka Kathi Roll', 'Whole Wheat Flour', 0.10
    UNION ALL SELECT 'Chicken Tikka Kathi Roll', 'Fresh Curd', 0.03
    UNION ALL SELECT 'Chicken Tikka Kathi Roll', 'Potatoes & Onions (Aloo-Pyaaz)', 0.04
    UNION ALL SELECT 'Chicken Tikka Kathi Roll', 'Amul Salted Butter & Cream', 0.01
    UNION ALL SELECT 'Special Kulhad Masala Chai', 'Assam CTC Chai Leaves', 0.01
    UNION ALL SELECT 'Special Kulhad Masala Chai', 'Amul Taaza Whole Milk', 0.15
    UNION ALL SELECT 'Special Kulhad Masala Chai', 'Granulated Sugar', 0.02
    UNION ALL SELECT 'Special Kulhad Masala Chai', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Punjabi Kesar Pista Lassi', 'Fresh Curd', 0.20
    UNION ALL SELECT 'Punjabi Kesar Pista Lassi', 'Granulated Sugar', 0.02
    UNION ALL SELECT 'Punjabi Kesar Pista Lassi', 'Pistachios', 0.01
    UNION ALL SELECT 'South Indian Filter Coffee', 'Coffee Powder', 0.01
    UNION ALL SELECT 'South Indian Filter Coffee', 'Amul Taaza Whole Milk', 0.15
    UNION ALL SELECT 'South Indian Filter Coffee', 'Granulated Sugar', 0.02
    UNION ALL SELECT 'Fresh Alphonso Mango Lassi', 'Fresh Curd', 0.15
    UNION ALL SELECT 'Fresh Alphonso Mango Lassi', 'Mango Pulp', 0.10
    UNION ALL SELECT 'Fresh Alphonso Mango Lassi', 'Granulated Sugar', 0.02
    UNION ALL SELECT 'Spiced Masala Nimbu Shikanji', 'Lemons', 1.00
    UNION ALL SELECT 'Spiced Masala Nimbu Shikanji', 'Soda Water', 0.20
    UNION ALL SELECT 'Spiced Masala Nimbu Shikanji', 'Mint Leaves', 0.01
    UNION ALL SELECT 'Spiced Masala Nimbu Shikanji', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Chilled Badam Kesar Milk', 'Amul Taaza Whole Milk', 0.25
    UNION ALL SELECT 'Chilled Badam Kesar Milk', 'Almonds', 0.01
    UNION ALL SELECT 'Chilled Badam Kesar Milk', 'Granulated Sugar', 0.02
    UNION ALL SELECT 'Chilled Badam Kesar Milk', 'Pistachios', 0.01
    UNION ALL SELECT 'Royal Shahi Paneer Rice Bowl', 'Fresh Malai Paneer', 0.15
    UNION ALL SELECT 'Royal Shahi Paneer Rice Bowl', 'Basmati Long Grain Rice', 0.10
    UNION ALL SELECT 'Royal Shahi Paneer Rice Bowl', 'Fresh Tomatoes', 0.08
    UNION ALL SELECT 'Royal Shahi Paneer Rice Bowl', 'Amul Salted Butter & Cream', 0.03
    UNION ALL SELECT 'Royal Shahi Paneer Rice Bowl', 'Amul Taaza Whole Milk', 0.05
    UNION ALL SELECT 'Royal Shahi Paneer Rice Bowl', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Hyderabadi Veg Dum Biryani', 'Basmati Long Grain Rice', 0.15
    UNION ALL SELECT 'Hyderabadi Veg Dum Biryani', 'Mixed Vegetables', 0.12
    UNION ALL SELECT 'Hyderabadi Veg Dum Biryani', 'Fresh Curd', 0.03
    UNION ALL SELECT 'Hyderabadi Veg Dum Biryani', 'Garam Masala & Indian Spices Mix', 0.02
    UNION ALL SELECT 'Dal Makhani & Jeera Rice Combo', 'Mixed Lentils', 0.10
    UNION ALL SELECT 'Dal Makhani & Jeera Rice Combo', 'Basmati Long Grain Rice', 0.10
    UNION ALL SELECT 'Dal Makhani & Jeera Rice Combo', 'Amul Salted Butter & Cream', 0.02
    UNION ALL SELECT 'Dal Makhani & Jeera Rice Combo', 'Amul Taaza Whole Milk', 0.05
    UNION ALL SELECT 'Dal Makhani & Jeera Rice Combo', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Punjabi Rajma Chawal Deluxe', 'Kidney Beans', 0.12
    UNION ALL SELECT 'Punjabi Rajma Chawal Deluxe', 'Basmati Long Grain Rice', 0.10
    UNION ALL SELECT 'Punjabi Rajma Chawal Deluxe', 'Fresh Tomatoes', 0.06
    UNION ALL SELECT 'Punjabi Rajma Chawal Deluxe', 'Potatoes & Onions (Aloo-Pyaaz)', 0.04
    UNION ALL SELECT 'Punjabi Rajma Chawal Deluxe', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Butter Chicken with Jeera Rice', 'Fresh Chicken', 0.18
    UNION ALL SELECT 'Butter Chicken with Jeera Rice', 'Basmati Long Grain Rice', 0.10
    UNION ALL SELECT 'Butter Chicken with Jeera Rice', 'Fresh Tomatoes', 0.08
    UNION ALL SELECT 'Butter Chicken with Jeera Rice', 'Amul Salted Butter & Cream', 0.03
    UNION ALL SELECT 'Butter Chicken with Jeera Rice', 'Amul Taaza Whole Milk', 0.05
    UNION ALL SELECT 'Butter Chicken with Jeera Rice', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Hot Gulab Jamun with Rabri (2 Pcs)', 'Khoya', 0.08
    UNION ALL SELECT 'Hot Gulab Jamun with Rabri (2 Pcs)', 'Amul Taaza Whole Milk', 0.05
    UNION ALL SELECT 'Hot Gulab Jamun with Rabri (2 Pcs)', 'Granulated Sugar', 0.03
    UNION ALL SELECT 'Anda Bhurji Pav', 'Eggs', 2.00
    UNION ALL SELECT 'Anda Bhurji Pav', 'Fresh Pav Bread Buns', 1.00
    UNION ALL SELECT 'Anda Bhurji Pav', 'Fresh Tomatoes', 0.04
    UNION ALL SELECT 'Anda Bhurji Pav', 'Potatoes & Onions (Aloo-Pyaaz)', 0.04
    UNION ALL SELECT 'Anda Bhurji Pav', 'Amul Salted Butter & Cream', 0.01
    UNION ALL SELECT 'Anda Bhurji Pav', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Masala Omelette & Toast', 'Eggs', 2.00
    UNION ALL SELECT 'Masala Omelette & Toast', 'Bread Slices', 2.00
    UNION ALL SELECT 'Masala Omelette & Toast', 'Fresh Tomatoes', 0.04
    UNION ALL SELECT 'Masala Omelette & Toast', 'Potatoes & Onions (Aloo-Pyaaz)', 0.03
    UNION ALL SELECT 'Masala Omelette & Toast', 'Amul Salted Butter & Cream', 0.01
    UNION ALL SELECT 'Masala Omelette & Toast', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Egg Paratha Roll', 'Eggs', 1.00
    UNION ALL SELECT 'Egg Paratha Roll', 'Whole Wheat Flour', 0.12
    UNION ALL SELECT 'Egg Paratha Roll', 'Potatoes & Onions (Aloo-Pyaaz)', 0.04
    UNION ALL SELECT 'Egg Paratha Roll', 'Fresh Curd', 0.02
    UNION ALL SELECT 'Egg Paratha Roll', 'Cooking Oil', 0.01
    UNION ALL SELECT 'Egg Paratha Roll', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Chicken Keema Paratha', 'Fresh Chicken', 0.16
    UNION ALL SELECT 'Chicken Keema Paratha', 'Whole Wheat Flour', 0.18
    UNION ALL SELECT 'Chicken Keema Paratha', 'Fresh Curd', 0.03
    UNION ALL SELECT 'Chicken Keema Paratha', 'Potatoes & Onions (Aloo-Pyaaz)', 0.04
    UNION ALL SELECT 'Chicken Keema Paratha', 'Cooking Oil', 0.01
    UNION ALL SELECT 'Chicken Keema Paratha', 'Garam Masala & Indian Spices Mix', 0.01
    UNION ALL SELECT 'Chicken Keema Pav', 'Fresh Chicken', 0.15
    UNION ALL SELECT 'Chicken Keema Pav', 'Fresh Pav Bread Buns', 1.00
    UNION ALL SELECT 'Chicken Keema Pav', 'Potatoes & Onions (Aloo-Pyaaz)', 0.04
    UNION ALL SELECT 'Chicken Keema Pav', 'Amul Salted Butter & Cream', 0.01
    UNION ALL SELECT 'Chicken Keema Pav', 'Garam Masala & Indian Spices Mix', 0.01
) recipe
JOIN menu_items menu_item ON menu_item.name = recipe.menu_name
JOIN inventory inventory_item ON inventory_item.ingredient_name = recipe.ingredient_name
WHERE NOT EXISTS (
    SELECT 1 FROM menu_item_ingredients existing
    WHERE existing.menu_item_id = menu_item.id AND existing.inventory_id = inventory_item.id
);
