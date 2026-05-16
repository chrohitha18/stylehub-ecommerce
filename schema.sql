-- =============================================
-- STYLEHUB E-COMMERCE DATABASE SCHEMA
-- SQLite-Compatible Version (Fixed & Complete)
-- =============================================

-- NOTE: This schema targets SQLite.
-- MySQL-specific syntax removed:
--   • CREATE DATABASE / USE  → not needed in SQLite
--   • AUTO_INCREMENT          → AUTOINCREMENT (or omit. INTEGER PRIMARY KEY is auto)
--   • ENUM(...)               → TEXT + CHECK constraint
--   • ON UPDATE CURRENT_TIMESTAMP → not supported. handle in app layer
--   • JSON columns            → stored as TEXT in SQLite

PRAGMA foreign_keys = ON;

-- =============================================
-- TABLE DEFINITIONS
-- =============================================

-- USERS TABLE
CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    avatar_url VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    -- Note: updated_at must be maintained by the application; SQLite has no ON UPDATE trigger
);

-- ADDRESSES TABLE
CREATE TABLE IF NOT EXISTS addresses (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INT NOT NULL,
    label VARCHAR(50) DEFAULT 'Home',
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    pincode VARCHAR(10) NOT NULL,
    country VARCHAR(100) DEFAULT 'India',
    is_default BOOLEAN DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- CATEGORIES TABLE
CREATE TABLE IF NOT EXISTS categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    parent_category TEXT NOT NULL CHECK(parent_category IN ('men','women','kids')),
    display_order INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- PRODUCTS TABLE
CREATE TABLE IF NOT EXISTS products (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    original_price DECIMAL(10,2),
    category TEXT NOT NULL CHECK(category IN ('men','women','kids')),
    subcategory VARCHAR(100),
    image_url VARCHAR(500),
    gallery_images TEXT,          -- JSON array stored as TEXT
    sizes TEXT,                   -- JSON array stored as TEXT
    colors TEXT,                  -- JSON array stored as TEXT
    rating DECIMAL(3,1) DEFAULT 4.0,
    reviews_count INT DEFAULT 0,
    brand VARCHAR(100),
    sku VARCHAR(100) UNIQUE,
    in_stock BOOLEAN DEFAULT 1,
    stock_quantity INT DEFAULT 50,
    tags TEXT,                    -- JSON array stored as TEXT
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- CART TABLE
CREATE TABLE IF NOT EXISTS cart (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    size VARCHAR(10),
    color VARCHAR(50),
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    UNIQUE(user_id, product_id, size, color)
);

-- WISHLIST TABLE
CREATE TABLE IF NOT EXISTS wishlist (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    UNIQUE(user_id, product_id)
);

-- ORDERS TABLE
CREATE TABLE IF NOT EXISTS orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INT NOT NULL,
    address_id INT,
    order_number VARCHAR(50) UNIQUE NOT NULL,
    status TEXT DEFAULT 'pending'
        CHECK(status IN ('pending','confirmed','processing','shipped',
                         'out_for_delivery','delivered','cancelled','returned')),
    subtotal DECIMAL(10,2) NOT NULL,
    discount DECIMAL(10,2) DEFAULT 0.00,
    shipping_charge DECIMAL(10,2) DEFAULT 0.00,
    total DECIMAL(10,2) NOT NULL,
    coupon_code VARCHAR(50),
    payment_method TEXT DEFAULT 'cod'
        CHECK(payment_method IN ('cod','upi','card','netbanking','wallet')),
    payment_status TEXT DEFAULT 'pending'
        CHECK(payment_status IN ('pending','paid','failed','refunded')),
    notes TEXT,
    ordered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (address_id) REFERENCES addresses(id) ON DELETE SET NULL
);

-- ORDER ITEMS TABLE
CREATE TABLE IF NOT EXISTS order_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    product_name VARCHAR(200) NOT NULL,
    product_image VARCHAR(500),
    brand VARCHAR(100),
    size VARCHAR(10),
    color VARCHAR(50),
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- REVIEWS TABLE
CREATE TABLE IF NOT EXISTS reviews (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id INT NOT NULL,
    user_id INT NOT NULL,
    order_item_id INT,
    rating TINYINT NOT NULL CHECK(rating BETWEEN 1 AND 5),
    title VARCHAR(200),
    body TEXT,
    images TEXT,                  -- JSON array stored as TEXT
    is_verified_purchase BOOLEAN DEFAULT 0,
    helpful_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (order_item_id) REFERENCES order_items(id) ON DELETE SET NULL,
    UNIQUE(product_id, user_id)   -- one review per user per product
);

-- COUPONS TABLE
CREATE TABLE IF NOT EXISTS coupons (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    code VARCHAR(50) UNIQUE NOT NULL,
    description VARCHAR(255),
    discount_type TEXT NOT NULL CHECK(discount_type IN ('flat','percent')),
    discount_value DECIMAL(10,2) NOT NULL,
    min_order_value DECIMAL(10,2) DEFAULT 0.00,
    max_discount DECIMAL(10,2),
    usage_limit INT DEFAULT 100,
    used_count INT DEFAULT 0,
    valid_from TIMESTAMP NOT NULL,
    valid_until TIMESTAMP NOT NULL,
    is_active BOOLEAN DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- BANNERS TABLE
CREATE TABLE IF NOT EXISTS banners (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title VARCHAR(200),
    subtitle VARCHAR(300),
    image_url VARCHAR(500) NOT NULL,
    link_url VARCHAR(500),
    position TEXT DEFAULT 'hero' CHECK(position IN ('hero','sidebar','promo')),
    display_order INT DEFAULT 0,
    is_active BOOLEAN DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- =============================================
-- SAMPLE PRODUCT DATA
-- FIXED: Duplicate image URLs corrected
-- =============================================

INSERT INTO products (name, description, price, original_price, category, subcategory, image_url, sizes, rating, reviews_count, brand, sku) VALUES

-- WOMEN'S CLOTHING
('Floral Wrap Midi Dress','Elegant floral print wrap dress with tie waist.',1299,2499,'women','dresses','https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=600','["XS","S","M","L","XL","XXL"]',4.5,238,'Zara','SH-0001'),
('Linen Blazer - Cream','Lightweight linen blazer in classic cream.',2199,3499,'women','tops','https://images.quince.com/rCnwD5zIt5FYwmgl6Jo0N/7eeb74750c8c2a1217fe8df0347c2044/W-JKT-53-SND_0658.jpg?w=1600&q=50&h=2000','["XS","S","M","L","XL"]',4.3,115,'H&M','SH-0002'),
('High-Waist Skinny Jeans','Classic high-waist skinny jeans with stretch comfort fabric.',1599,2799,'women','bottoms','https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=600','["XS","S","M","L","XL","XXL"]',4.4,412,'Levis','SH-0003'),
('Oversized Knit Sweater','Cozy oversized knit in warm camel tone.',1799,2999,'women','tops','https://i.pinimg.com/736x/47/0c/3f/470c3f6a40a3c0d8f9b72f80fecb5db5.jpg','["XS","S","M","L","XL"]',4.6,189,'Mango','SH-0004'),
('Pleated Midi Skirt - Blush','Flowy pleated midi skirt in soft blush pink.',1099,1899,'women','bottoms','https://images.unsplash.com/photo-1583496661160-fb5886a0aaaa?w=600','["XS","S","M","L","XL","XXL"]',4.2,97,'Zara','SH-0005'),
('Silk Camisole Dress','Luxurious satin-finish camisole top.',899,1499,'women','dresses','https://images.garmentory.com/images/4097339/original/Silk-Cami-Dress-20200826213220.jpg?1598477543','["XS","S","M","L","XL"]',4.1,203,'H&M','SH-0006'),
('Wide Leg Trousers - Beige','Elegant wide leg trousers in neutral beige.',1499,2699,'women','bottoms','https://www.daisy-grace.com/cdn/shop/files/KIC_156-3024-0838-180_model3_1_700x.jpg?v=1721046526','["XS","S","M","L","XL","XXL"]',4.5,167,'Mango','SH-0007'),
('Puff Sleeve Top','Romantic puff sleeve Top in crisp white.',1199,1999,'women','tops','https://n.nordstrommedia.com/it/a56fec8e-9225-4ae2-a6de-e26e06f8688c.jpeg?h=365&w=240&dpr=2','["XS","S","M","L","XL"]',4.3,88,'Zara','SH-0008'),
('Jumpsuit -  Yellow','Minimalist slip dress in sage green.',1399,2299,'women','dresses','https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=600','["XS","S","M","L","XL","XXL"]',4.4,156,'ASOS','SH-0009'),
('Cropped Denim Jacket','Classic cropped denim jacket with distressed details.',1899,2999,'women','jackets','https://images.unsplash.com/photo-1544022613-e87ca75a784a?w=600','["XS","S","M","L","XL"]',4.6,321,'Levis','SH-0010'),

-- WOMEN'S FOOTWEAR
('Block Heel Mules - Tan','Comfortable block heel mules in tan leather.',2499,3999,'women','footwear','https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=600','["36","37","38","39","40","41"]',4.4,145,'Steve Madden','SH-0011'),
('Red Sneakers Classic','Clean minimal white leather sneakers.',2999,4499,'women','footwear','https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600','["35","36","37","38","39","40","41"]',4.7,892,'Adidas','SH-0012'),
('Strappy Heeled Sandals','Delicate strappy sandals with slim heel.',1899,3299,'women','footwear','https://images.unsplash.com/photo-1603487742131-4160ec999306?w=600','["35","36","37","38","39","40"]',4.2,67,'Zara','SH-0013'),

-- WOMEN'S BAGS
('Structured Tote Bag - Black','Professional structured tote in vegan leather.',3499,5499,'women','bags','https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=600','["One Size"]',4.6,234,'Charles & Keith','SH-0014'),
('Mini Crossbody Bag','Compact crossbody bag with adjustable strap.',1799,2799,'women','bags','https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=600','["One Size"]',4.3,178,'Mango','SH-0015'),
('Quilted Chain Shoulder Bag','Luxe quilted shoulder bag with gold chain strap.',4999,7999,'women','bags','https://images.unsplash.com/photo-1591561954557-26941169b49e?w=600','["One Size"]',4.8,312,'Aldo','SH-0016'),
('Wooden Straw Basket Bag','Handwoven straw tote bag with leather handles.',1899,2999,'women','bags','https://tse2.mm.bing.net/th/id/OIP.7AeImz_IjSMusbJb9prEVAHaKs?pid=Api&P=0&h=180','["One Size"]',4.4,134,'Mango','SH-0017'),
('Suede Hobo Bag - Caramel','Soft suede hobo bag in rich caramel tone.',3299,5499,'women','bags','https://images.unsplash.com/photo-1566150905458-1bf1fc113f0d?w=600','["One Size"]',4.5,98,'Charles & Keith','SH-0018'),
('Winter Jacket','Elegant croc-embossed evening clutch in deep wine.',1599,2799,'women','jackets','https://images.unsplash.com/photo-1601924994987-69e26d50dc26?w=600','["One Size"]',4.3,76,'Accessorize','SH-0019'),
('Oversized Shopper Tote - Canvas','Durable canvas oversized shopper in natural ecru.',1299,1999,'women','bags','https://assets.myntassets.com/h_200,w_200,c_fill,g_auto/h_1440,q_100,w_1080/v1/assets/images/16987032/2022/7/22/e3215c5d-e218-4b97-bbde-1901087591bd1658487199898-STYBUZZ-Peach-Coloured-Floral-Textured-Oversized-Shopper-Tot-1.jpg','["One Size"]',4.2,211,'H&M','SH-0020'),
('Bamboo Top Handle Bag','Chic structured bag with curved bamboo top handles.',2799,4299,'women','bags','https://media.gucci.com/style/DarkGray_Center_0_0_2400x2400/1720110681/805832_AADVW_9715_002_061_0000_Light-Mini-bamboo-top-handle-tote-bag.jpg','["One Size"]',4.6,88,'Zara','SH-0021'),

-- WOMEN'S SHOES NEW
('Ballet Flats - Nude','Classic round-toe ballet flats in nude leather.',1999,2999,'women','footwear','https://tse1.mm.bing.net/th/id/OIP.qIoCW9KsckImT5skc72w0QHaJ4?pid=Api&P=0&h=180','["35","36","37","38","39","40","41"]',4.5,267,'Clarks','SH-0022'),
('Platform Loafers - Black','Chunky platform loafers with gold hardware.',2799,4299,'women','footwear','https://tse1.mm.bing.net/th/id/OIP.l9lp4LOOJazDwWVbiu7c7gHaIX?pid=Api&P=0&h=180','["35","36","37","38","39","40","41"]',4.4,189,'Steve Madden','SH-0023'),
('Knee-High Boots - Chocolate Brown','Sleek knee-high boots in chocolate brown faux leather.',4499,6999,'women','footwear','https://cdn.yoursclothing.com/Images/ProductImages/0881f460-be2b-49_240448_A.jpg','["36","37","38","39","40","41"]',4.6,143,'Aldo','SH-0024'),
('Espadrille Wedge Sandals','Summer-ready espadrille wedge sandals with ankle tie.',1799,2799,'women','footwear','https://images.unsplash.com/photo-1596703263926-eb0762ee17e4?w=600','["35","36","37","38","39","40","41"]',4.3,95,'Zara','SH-0025'),

-- MEN'S CLOTHING
('Classic Oxford Shirt - White','Crisp white Oxford button-down shirt.',1499,2499,'men','shirts','https://m.media-amazon.com/images/I/61Kzh2K7teL._AC_SL1320_.jpg','["XS","S","M","L","XL","XXL"]',4.4,312,'Arrow','SH-0026'),
('Slim Fit Chinos - Navy','Smart slim fit chinos in classic navy.',1799,2999,'men','bottoms','https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=600','["28","30","32","34","36","38"]',4.5,256,'H&M','SH-0027'),
('Polo T-Shirt - Olive','Classic polo in breathable cotton pique.',999,1699,'men','tshirts','https://dms.mydukaan.io/original/jpeg/media/c9c81d2d-1b0c-4218-997b-b7a8fa0b63ff.jpg','["XS","S","M","L","XL","XXL"]',4.3,445,'Ralph Lauren','SH-0028'),
('Bomber Jacket - Brown','Trendy bomber jacket in olive green.',2999,4999,'men','jackets','https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=600','["S","M","L","XL","XXL"]',4.6,189,'Zara','SH-0029'),
('Straight Fit Denim Jeans','Authentic straight cut denim.',1899,2999,'men','bottoms','https://images.unsplash.com/photo-1542272604-787c3835535d?w=600','["28","30","32","34","36","38","40"]',4.5,678,'Levis','SH-0030'),
('Graphic Tee - Abstract Print','Cool oversized graphic tee with abstract art print.',799,1299,'men','tshirts','https://images.unsplash.com/photo-1503341504253-dff4815485f1?w=600','["XS","S","M","L","XL","XXL"]',4.1,234,'H&M','SH-0031'),
('Formal Blazer - Charcoal','Sharp charcoal blazer for formal occasions.',4499,6999,'men','jackets','https://images.unsplash.com/photo-1507679799987-c73779587ccf?w=600','["36","38","40","42","44","46"]',4.7,123,'Raymond','SH-0032'),
('Linen Shorts ','Relaxed linen shorts for warm days.',899,1499,'men','bottoms','https://assets.timberland.eu/images/t_img/f_auto,h_650,w_650,e_sharpen:60/dpr_2.0/v1736785281/TB0A2FD5EOL-HERO/Cotton-Linen-Shorts-for-Men-in-Light-Green.png','["S","M","L","XL","XXL"]',4.2,98,'Mango','SH-0033'),
('Zip-Up Hoodie - Grey','Classic zip-up hoodie in marl grey.',1599,2499,'men','tops','https://m.media-amazon.com/images/I/81FJanxBoUL._AC_UF894,1000_QL80_.jpg','["XS","S","M","L","XL","XXL"]',4.4,367,'Nike','SH-0034'),

-- MEN'S FOOTWEAR
('Running Shoes - Black/White','Lightweight running shoes with responsive cushioning.',3999,5999,'men','footwear','https://images.unsplash.com/photo-1460353581641-37baddab0fa2?w=600','["6","7","8","9","10","11","12"]',4.6,567,'Nike','SH-0035'),
('Leather Derby Shoes','Classic brogue detail leather derby shoes.',4999,7499,'men','footwear','https://images.unsplash.com/photo-1614252235316-8c857d38b5f4?w=600','["6","7","8","9","10","11"]',4.5,123,'Clarks','SH-0036'),
('Canvas Slip-On Sneakers','Easy-wear canvas slip-ons in classic navy.',1499,2299,'men','footwear','https://images.unsplash.com/photo-1525966222134-fcfa99b8ae77?w=600','["6","7","8","9","10","11","12"]',4.3,289,'Vans','SH-0037'),

-- MEN'S BAGS
('Leather Messenger Bag','Genuine leather messenger bag with laptop compartment.',4999,7999,'men','bags','https://m.media-amazon.com/images/I/81usXTucWNL._AC_.jpg','["One Size"]',4.7,145,'Fossil','SH-0038'),
('Canvas Backpack - Black','Durable canvas backpack with multiple compartments.',2499,3999,'men','bags','https://images.stockx.com/images/Supreme-Canvas-Backpack-White.jpg?fit=fill&bg=FFFFFF&w=700&h=500&auto=format,compress&q=90&dpr=2&trim=color&updated_at=1606320738','["One Size"]',4.4,234,'Wildcraft','SH-0039'),

-- MEN'S SHOES NEW
('Suede Chelsea Boots - Tan','Smart suede Chelsea boots with elastic side panels.',3999,5999,'men','footwear','https://images.unsplash.com/photo-1638247025967-b4e38f787b76?w=600','["6","7","8","9","10","11","12"]',4.5,178,'Clarks','SH-0040'),
('High-Top Canvas Sneakers - Red','Iconic high-top canvas sneakers in bold red.',1999,2999,'men','footwear','https://images.unsplash.com/photo-1607522370275-f14206abe5d3?w=600','["6","7","8","9","10","11","12"]',4.4,345,'Converse','SH-0041'),
('Leather Loafers - Cognac','Classic penny loafers in cognac leather.',3499,4999,'men','footwear','https://images.unsplash.com/photo-1559563458-527698bf5295?w=600','["6","7","8","9","10","11"]',4.6,112,'Hush Puppies','SH-0042'),
('Trail Running Shoes - Grey/Orange','Rugged trail running shoes with aggressive grip sole.',4999,6999,'men','footwear','https://tse3.mm.bing.net/th/id/OIP.PpwXMiQNkaHcFl5N5BKwFAHaHa?pid=Api&P=0&h=180','["6","7","8","9","10","11","12"]',4.7,423,'Salomon','SH-0043'),

-- MEN'S BAGS NEW
('Slim Laptop Briefcase - Black','Sleek slim briefcase for 15" laptop.',3499,5499,'men','bags','https://m.media-amazon.com/images/I/71zAwu0d8UL._AC_SL1500_.jpg','["One Size"]',4.5,167,'Samsonite','SH-0044'),
('Gym Duffle Bag - Navy','Spacious duffle bag with separate shoe compartment.',2199,3299,'men','bags','https://tse1.mm.bing.net/th/id/OIP.wVMfZv9ZAi4WskHYmcTgAAHaHa?pid=Api&P=0&h=180','["One Size"]',4.3,289,'Nike','SH-0045'),

-- KIDS' CLOTHING
('Rainbow Stripe T-Shirt','Bright rainbow striped tee in soft cotton.',599,999,'kids','tshirts','https://i.pinimg.com/originals/21/b4/6a/21b46a1af233adf1393145aba74a16f9.jpg','["2-3Y","3-4Y","4-5Y","5-6Y","6-7Y","7-8Y"]',4.5,189,'H&M Kids','SH-0046'),
('Denim Dungarees','Classic denim dungarees with adjustable straps.',1199,1999,'kids','bottoms','https://image.hm.com/assets/hm/b0/3c/b03c02ba2cb6e7879c986f71d2f4669bdb92dcb0.jpg?imwidth=2160','["1-2Y","2-3Y","3-4Y","4-5Y","5-6Y"]',4.6,234,'Mothercare','SH-0047'),
('Floral Frock - Pink','Sweet floral print frock with puff sleeves.',899,1499,'kids','dresses','https://5.imimg.com/data5/SELLER/Default/2024/1/377316541/XY/QV/ZZ/66098916/kids-printed-frock-1000x1000.jpg','["1-2Y","2-3Y","3-4Y","4-5Y","5-6Y","6-7Y"]',4.4,156,'Zara Kids','SH-0048'),
('Boys Cargo Joggers','Comfortable cargo-style joggers with elasticated waist.',799,1299,'kids','bottoms','https://i5.walmartimages.com/seo/Dezsed-Boys-Cargo-Joggers-Pants-Elastic-Waist-Casual-Jogging-Trousers-Lightweight-Baggy-Sweatpants-for-Kids-7-Years-Army-Green_74f8f8ce-2ed1-4a33-87f5-f2bf105e1baf.945a30db0bfc04c0233a1bd1ca47bcad.jpeg','["3-4Y","4-5Y","5-6Y","6-7Y","7-8Y","8-9Y"]',4.3,112,'H&M Kids','SH-0049'),
('Cosy Fleece Jacket - Teal','Super soft fleece zip-up jacket.',1099,1799,'kids','jackets','https://content.backcountry.com/images/items/large/PAT/PATZAYV/CASGRE.jpg','["2-3Y","3-4Y","4-5Y","5-6Y","6-7Y","7-8Y"]',4.5,87,'Next','SH-0050'),
('Summer Shorts Set','Matching shorts and tee set in vibrant print.',699,1199,'kids','sets','https://i5.walmartimages.com/seo/ASFGIMUJ-Toddler-Boys-Outfits-Two-Piece-Summer-Shorts-Sets-Kids-Summer-Color-Block-Short-Sleeve-Shirts-Top-Shorts-Set-Clothing-Sets-Size-4-5-Years_d4007a50-5142-469e-818b-e6cc081aee02.4dfb935b2bedaa2a2b9993704dcc7fe6.jpeg','["2-3Y","3-4Y","4-5Y","5-6Y","6-7Y"]',4.4,145,'Mothercare','SH-0051'),

-- KIDS' FOOTWEAR
('Light-Up Sneakers','Fun LED light-up sneakers kids love.',1299,1999,'kids','footwear','https://images.unsplash.com/photo-1551107696-a4b0c5a0d9a2?w=600','["5UK","6UK","7UK","8UK","9UK","10UK","11UK"]',4.7,456,'Skechers','SH-0052'),
('Rubber Rain Boots - Yellow','Classic yellow rain boots.',999,1599,'kids','footwear','https://m.media-amazon.com/images/I/61geq73PpgL._AC_SL1500_.jpg','["5UK","6UK","7UK","8UK","9UK","10UK"]',4.5,234,'Hunter','SH-0053'),
('Canvas School Shoes','Smart lace-up canvas shoes.',799,1299,'kids','footwear','https://images.unsplash.com/photo-1560769629-975ec94e6a86?w=600','["5UK","6UK","7UK","8UK","9UK","10UK","11UK"]',4.3,178,'Bata','SH-0054'),

-- KIDS' WEAR NEW
('Dinosaur Print  Set','Super soft cotton pyjama set with all-over dinosaur print.',799,1299,'kids','nightwear','https://www.bigw.com.au/medias/sys_master/images/images/hc1/h55/98631967932446.jpg','["2-3Y","3-4Y","4-5Y","5-6Y","6-7Y","7-8Y"]',4.8,312,'Mothercare','SH-0055'),
('Girls Tutu Party Dress - Purple','Gorgeous tutu party dress with sparkling bodice and layered tulle skirt.',1499,2499,'kids','dresses','https://i5.walmartimages.com/seo/Arshiner-Girls-Fall-Dress-Toddler-Tutu-Velvet-Tulle-Winter-Long-Sleeve-Formal-Dresses-Navy-size-5_2518f28d-a8f3-4ecf-adc1-9581c51906a0.40659e4561f97ed603a4d670539c97ce.jpeg?odnHeight=576&odnWidth=576&odnBg=FFFFFF','["2-3Y","3-4Y","4-5Y","5-6Y","6-7Y"]',4.7,189,'Zara Kids','SH-0056'),
('Boys Graphic Hoodie - Blue','Cosy brushed fleece hoodie with fun space graphic.',1099,1799,'kids','tops','https://media.very.co.uk/i/very/WG2EB_SQ1_0000000020_BLUE_MDf?$pdp_300x400_x2$&fmt=jpg','["3-4Y","4-5Y","5-6Y","6-7Y","7-8Y","8-9Y","9-10Y"]',4.5,156,'H&M Kids','SH-0057'),
('Unisex Puffer Vest - Red','Lightweight puffer vest in bold red.',1299,1999,'kids','jackets','https://tse4.mm.bing.net/th/id/OIP.FoiYqRb8u0QesS1cAQp2pgHaJ4?pid=Api&P=0&h=180','["2-3Y","3-4Y","4-5Y","5-6Y","6-7Y","7-8Y"]',4.4,98,'Next','SH-0058'),
('Boys Formal Suit Set - Navy','Adorable 3-piece formal suit in navy.',2499,3999,'kids','sets','https://m.media-amazon.com/images/I/51V307OZ58L.jpg','["2-3Y","3-4Y","4-5Y","5-6Y","6-7Y","7-8Y"]',4.5,134,'Marks & Spencer','SH-0060'),
('Kids Waterproof Rain Jacket - Yellow','Hooded waterproof rain jacket with taped seams.',1799,2799,'kids','jackets','https://i5.walmartimages.com/seo/Esaierr-Toddler-Baby-Hooded-Rain-Jackets-Kids-Boys-Girls-Windbreaker-Rain-Jacket-Waterproof-Rain-Jackets-Casual-Solid-Long-Sleeve-Outwear-for-2-10Y_36b99b4b-1a74-4aef-85e6-3af2acf202f1.02f717e3afe8fc057d464d2fcd7c30bf.jpeg','["2-3Y","3-4Y","4-5Y","5-6Y","6-7Y","7-8Y","8-9Y"]',4.6,201,'Regatta','SH-0061'),

-- KIDS' SHOES NEW
('Kids Velcro Trainers - Blue','Easy velcro strap trainers for toddlers.',1099,1699,'kids','footwear','https://tse3.mm.bing.net/th/id/OIP.pjA49oGBWYnWCcmqRuykkgHaHa?pid=Api&P=0&h=180','["5UK","6UK","7UK","8UK","9UK","10UK","11UK"]',4.6,312,'Clarks','SH-0062'),
('Kids Football Boots - Black','Junior football boots with moulded studs.',1599,2499,'kids','footwear','https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa?w=600','["3UK","4UK","5UK","6UK","7UK","8UK","9UK"]',4.5,178,'Nike Kids','SH-0063'),
('Glitter Mary Jane Shoes','Sparkling glitter Mary Jane party shoes.',1299,1999,'kids','footwear','https://tse4.mm.bing.net/th/id/OIP.FoMk6H5Ayj-0VT4zxsJKIwHaHa?pid=Api&P=0&h=180','["5UK","6UK","7UK","8UK","9UK","10UK"]',4.7,234,'Lelli Kelly','SH-0064');


-- =============================================
-- SAMPLE COUPONS
-- =============================================

INSERT OR IGNORE INTO coupons (code, description, discount_type, discount_value, min_order_value, max_discount, usage_limit, valid_from, valid_until) VALUES
('WELCOME10','Welcome offer - 10% off your first order','percent',10.00,500.00,300.00,1000,'2025-01-01','2026-12-31'),
('FLAT200','Flat ₹200 off on orders above ₹1500','flat',200.00,1500.00,NULL,500,'2025-01-01','2026-06-30'),
('STYLE25','25% off sitewide - limited time','percent',25.00,1000.00,500.00,200,'2025-01-01','2026-06-30'),
('KIDSFEST','15% off all kids products','percent',15.00,499.00,200.00,300,'2025-01-01','2026-07-31'),
('FREESHIP','Free shipping on all orders','flat',99.00,0.00,99.00,9999,'2025-01-01','2026-12-31');


-- =============================================
-- SAMPLE BANNERS
-- =============================================

INSERT OR IGNORE INTO banners (title, subtitle, image_url, link_url, position, display_order) VALUES
('New Season Arrivals','Discover the latest styles for every occasion','https://images.unsplash.com/photo-1469334031218-e382a71b716b?w=1200','/women','hero',1),
('Men''s Edit','Sharp looks for every occasion','https://images.unsplash.com/photo-1490578474895-699cd4e2cf59?w=1200','/men','hero',2),
('Kids Collection','Fun, comfy styles for little explorers','https://images.unsplash.com/photo-1503454537195-1dcabb73ffb9?w=1200','/kids','hero',3),
('Handbag Heaven','Up to 40% off premium bags','https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=600','/women/bags','promo',1),
('Shoe Season','Step into the new season','https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600','/women/footwear','promo',2);


-- =============================================
-- VIEWS
-- =============================================

CREATE VIEW IF NOT EXISTS vw_products_with_discount AS
SELECT id, name, category, subcategory, brand,
       price, original_price,
       CASE
           WHEN original_price IS NOT NULL AND original_price > price
           THEN ROUND(((original_price - price) / original_price) * 100)
           ELSE 0
       END AS discount_percent,
       rating, reviews_count, in_stock, image_url
FROM products;

CREATE VIEW IF NOT EXISTS vw_cart_details AS
SELECT c.id AS cart_id, c.user_id, c.product_id, c.quantity, c.size,
       p.name AS product_name, p.brand, p.image_url,
       p.price AS unit_price,
       (p.price * c.quantity) AS line_total
FROM cart c
JOIN products p ON c.product_id = p.id;

CREATE VIEW IF NOT EXISTS vw_order_summary AS
SELECT o.id AS order_id, o.order_number,
       u.name AS customer_name, u.email,
       o.status, o.total, o.payment_method, o.payment_status,
       COUNT(oi.id) AS item_count, o.ordered_at
FROM orders o
JOIN users u ON o.user_id = u.id
LEFT JOIN order_items oi ON o.id = oi.order_id
GROUP BY o.id;
