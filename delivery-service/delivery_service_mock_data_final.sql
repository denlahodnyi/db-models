-- customers + customer_addresses
WITH customers AS (
    INSERT INTO develop.customers (customer_id, name, phone, email, created_at)
    SELECT 
        uuidv7(), 
        names.first_name || ' ' || names.last_name, 
        '+1' || random(1000000000, 9999999999),
        lower(names.first_name) || (ARRAY['_', '-'])[random(1, 2)] || lower(names.last_name) || (ARRAY['@gmail.com', '@yahoo.com', '@hotmail.com'])[random(1, 3)],
        (current_date - random(500, 1000))::timestamp + make_time(random(0, 23), random(0, 59), random(0, 59))
    FROM (
        SELECT
            (ARRAY[
                'James','John','Robert','Michael','William','David','Richard','Joseph','Thomas','Charles',
                'Christopher','Daniel','Matthew','Anthony','Mark','Donald','Steven','Paul','Andrew','Joshua',
                'Kenneth','Kevin','Brian','George','Edward','Ronald','Timothy','Jason','Jeffrey','Ryan',
                'Jacob','Gary','Nicholas','Eric','Jonathan','Stephen','Larry','Justin','Scott','Brandon',
                'Benjamin','Samuel','Gregory','Alexander','Patrick','Frank','Raymond','Jack','Dennis','Jerry',
                'Tyler','Aaron','Jose','Adam','Nathan','Henry','Douglas','Zachary','Peter','Kyle',
                'Walter','Ethan','Jeremy','Harold','Keith','Christian','Roger','Noah','Gerald','Carl',
                'Terry','Sean','Austin','Arthur','Lawrence','Jesse','Dylan','Bryan','Joe','Jordan',
                'Billy','Bruce','Albert','Willie','Gabriel','Logan','Alan','Juan','Wayne','Roy',
                'Ralph','Randy','Eugene','Vincent','Russell','Louis','Philip','Bobby','Johnny','Bradley'
                ])[random(1, 7)] first_name,
            (ARRAY[
                'Smith','Johnson','Williams','Brown','Jones','Garcia','Miller','Davis','Rodriguez','Martinez',
                'Hernandez','Lopez','Gonzalez','Wilson','Anderson','Thomas','Taylor','Moore','Jackson','Martin',
                'Lee','Perez','Thompson','White','Harris','Sanchez','Clark','Ramirez','Lewis','Robinson',
                'Walker','Young','Allen','King','Wright','Scott','Torres','Nguyen','Hill','Flores',
                'Green','Adams','Nelson','Baker','Hall','Rivera','Campbell','Mitchell','Carter','Roberts',
                'Gomez','Phillips','Evans','Turner','Diaz','Parker','Cruz','Edwards','Collins','Reyes',
                'Stewart','Morris','Morales','Murphy','Cook','Rogers','Gutierrez','Ortiz','Morgan','Cooper',
                'Peterson','Bailey','Reed','Kelly','Howard','Ramos','Kim','Cox','Ward','Richardson',
                'Watson','Brooks','Chavez','Wood','James','Bennett','Gray','Mendoza','Ruiz','Hughes',
                'Price','Alvarez','Castillo','Sanders','Patel','Myers','Long','Ross','Foster','Jimenez'
                ])[random(1, 7)] last_name
        FROM generate_series(1, 10)
    ) names
    ON CONFLICT DO NOTHING
    RETURNING *
)
INSERT INTO develop.customer_addresses (address_id, customer_id, address, is_default)
SELECT
    uuidv7(),
    customers.customer_id,
    jsonb_build_object('city', 'New Vegas', 'street', random(1, 50) || ' ' || (ARRAY['Oak', 'Baker', 'Market', 'Main'])[random(1,4)] || ' Street'),
    TRUE
FROM customers;

-- users
INSERT INTO develop.users (user_id, first_name, last_name, email, phone, created_at)
SELECT
    uuidv7(),
    names.first_name,
    names.last_name,
    lower(names.first_name) || (ARRAY['_', '-'])[random(1, 2)] || lower(names.last_name) || (ARRAY['@gmail.com', '@yahoo.com', '@hotmail.com'])[random(1, 3)],
    '+1' || random(1000000000, 9999999999),
    (current_date - random(500, 1000))::timestamp + make_time(random(0, 23), random(0, 59), random(0, 59))
FROM (
    SELECT
        (ARRAY['Lars', 'Samuel', 'Linda', 'Juliet', 'Bill'])[random(1, 5)] first_name,
        (ARRAY['Lee', 'Cook', 'Clansy', 'Milik', 'Potter'])[random(1, 5)] last_name
    FROM generate_series(1, 5)
) names
ON CONFLICT DO NOTHING;

-- couriers
INSERT INTO develop.couriers (courier_id, first_name, last_name, phone, driver_license, status, created_at)
SELECT
    uuidv7(),
    names.first_name,
    names.last_name,
    '+1' || random(1000000000, 9999999999),
    CASE random(0, 1)
        WHEN 1 THEN random(100000, 999999)
        ELSE NULL
    END,
    'online',
    (current_date - random(500, 1000))::timestamp + make_time(random(0, 23), random(0, 59), random(0, 59))
FROM (
    SELECT
        (ARRAY[
            'Dash','Rocket','Turbo','Flash','Zoom','Bolt','Nitro','Skippy','Bingo','Lucky',
            'Speedy','Ace','Maverick','Scooter','Rider','Diesel','Shadow','Blaze','Frost','Sunny',
            'Smiley','Chip','Sparky','Peanut','Moose','Bear','Panda','Otter','Penguin','Waffles',
            'Pickles','Nacho','Taco','Muffin','Cookie','Noodle','Popcorn','Bubbles','Fizz','Zippy',
            'Rex','Bandit','Rascal','Buster','Comet','Echo','Jazz','Nova','Pixel','Yeti'
            ])[random(1, 5)] first_name,
        (ARRAY[
            'Fastfeet','Quickman','Roadrunner','Swift','Speedster','Wheelson','Pedals','Zoomer','Rushmore','Overtake',
            'Latebreaker','Turner','Drifter','Skidmark','Fuelman','Handlebar','Kickstand','Tailwind','Slipstream','Gearbox',
            'Hotwheels','Scooterson','McDelivery','Parcelson','Dropoff','Boxcarrier','Snackrunner','Burgerman','Pizzaway','Friesworth',
            'Coffeego','Donutson','Nugget','Cheeseburger','Milkshake','Pepperoni','Mustard','Ketchup','Relish','Pickle',
            'Thunder','Lightning','Storm','Windwalker','Cloud','Moon','Starlight','Fox','Wolf','Raccoon'
            ])[random(1, 7)] last_name
    FROM generate_series(1, 10)
) names
ON CONFLICT DO NOTHING;

-- vehicles
INSERT INTO develop.vehicles (type, vehicle_number, model, created_at)
SELECT
    veh,
    CASE WHEN veh = 'bicycle' THEN 'n/a' -- TODO: remove n/a
         ELSE 'GG' || random(1111, 9999) || 'GG'
    END,
    CASE veh WHEN 'car' THEN (ARRAY['Toyota Corolla', 'Renault Logan', 'Skoda Octavia', 'Volkswagen Golf', 'Hyundai i30'])[random(1, 5)]
             WHEN 'motorbike' THEN (ARRAY['Honda CB500F', 'Yamaha MT-07', 'Kawasaki Z650', 'Suzuki SV650'])[random(1, 4)]
             WHEN 'scooter' THEN (ARRAY['Honda Dio', 'Yamaha NMAX 125', 'Honda PCX 125', 'Suzuki Address 125'])[random(1, 4)]
             ELSE NULL
    END,
    (current_date - 1000)::timestamp + make_time(random(0, 23), random(0, 59), random(0, 59))
FROM (
    SELECT generate_series(1, 20), (enum_range(NULL::develop.vehicle_type))[random(1, array_length(enum_range(NULL::develop.vehicle_type), 1))] veh
) rnd
ON CONFLICT DO NOTHING;

-- vehicles + couriers
INSERT INTO develop.courier_vehicles (vehicle_id, courier_id, assigned_at)
WITH couriers AS (
    SELECT courier_id, created_at, row_number() OVER (ORDER BY random()) rn FROM develop.couriers
),
vehicles AS (
    SELECT vehicle_id, row_number() OVER (ORDER BY random()) rn FROM develop.vehicles
)
SELECT vehicle_id, courier_id, created_at
FROM vehicles v
LEFT JOIN couriers c
    ON c.rn = v.rn
WHERE courier_id IS NOT NULL; 

-- partners + products mock data
DO $$
    DECLARE
        i int = 1;
        partner json;
        product json;
        created_partner record;
        partners json[] = ARRAY[
            json_object(
                'partner_name': 'Purr & Paw',
                'description': 'Pet Store',
                'category': 'shop',
                'stock_items': json_array(
                    json_object(
                        'name': 'Premium Dog Food',
                        'units': 'pc',
                        'start_qty': 80
                    ),
                    json_object(
                        'name': 'Cat Food Salmon 1kg',
                        'units': 'pc',
                        'start_qty': 60
                    )
                ),
                'products': json_array(
                    json_object(
                        'category': 'Dog Food',
                        'name': 'Dog Food Premium 2kg',
                        'price': 850,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object(
                                'name': 'Premium Dog Food',
                                'required_qty': 1
                            ),
                            json_object(
                                'name': 'Cat Food Salmon 1kg',
                                'required_qty': 1
                            )
                        )
                    )
                )
            ),
            json_object(
                'partner_name': 'Brew Corner',
                'description': 'Coffee Shop',
                'category': 'food',
                'stock_items': json_array(
                    json_object(
                        'name': 'Coffee Beans',
                        'units': 'g',
                        'start_qty': 25000
                    ),
                    json_object(
                        'name': 'Milk',
                        'units': 'ml',
                        'start_qty': 90000
                    ),
                    json_object(
                        'name': 'Croissant',
                        'units': 'pc',
                        'start_qty': 50
                    )
                ),
                'products': json_array(
                    json_object(
                        'category': 'Coffee',
                        'name': 'Cappuccino',
                        'price': 95,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object(
                                'name': 'Coffee Beans',
                                'required_qty': 18
                            ),
                            json_object(
                                'name': 'Milk',
                                'required_qty': 180
                            )
                        )
                    ),
                    json_object(
                        'category': 'Coffee',
                        'name': 'Espresso',
                        'price': 70,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object(
                                'name': 'Coffee Beans',
                                'required_qty': 18
                            )
                        )
                    ),
                    json_object(
                        'category': 'Desserts',
                        'name': 'Croissant',
                        'price': 120,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object(
                                'name': 'Croissant',
                                'required_qty': 1
                            )
                        )
                    ),
                    json_object(
                        'category': 'Coffee',
                        'name': 'Extra Shot',
                        'price': 25,
                        'can_order': false,
                        'product_stock_items': json_array(
                            json_object(
                                'name': 'Coffee Beans',
                                'required_qty': 18
                            )
                        )
                    )
                ),
                'product_options': json_array(
                    json_object(
                        'product': 'Cappuccino',
                        'option': 'Extra Shot',
                        'min': 0,
                        'max': 2,
                        'default': 0,
                        'price': null
                    ),
                    json_object(
                        'product': 'Espresso',
                        'option': 'Extra Shot',
                        'min': 0,
                        'max': 2,
                        'default': 0,
                        'price': null
                    )
                )
            ),
            json_object(
                'partner_name': 'Napoli Pizza',
                'description': 'Pizzeria',
                'category': 'food',
                'stock_items': json_array(
                    json_object('name': 'Pizza Dough', 'units': 'pc', 'start_qty': 120),
                    json_object('name': 'Mozzarella', 'units': 'g', 'start_qty': 40000),
                    json_object('name': 'Pepperoni', 'units': 'g', 'start_qty': 20000),
                    json_object('name': 'Tomato Sauce', 'units': 'ml', 'start_qty': 35000),
                    json_object('name': 'Mushrooms', 'units': 'g', 'start_qty': 18000),
                    json_object('name': 'Olives', 'units': 'g', 'start_qty': 15000),
                    json_object('name': 'Jalapeño', 'units': 'g', 'start_qty': 8000),
                    json_object('name': 'BBQ Sauce', 'units': 'ml', 'start_qty': 8000),
                    json_object('name': 'Cola 0.5L', 'units': 'pc', 'start_qty': 150),
                    json_object('name': 'Tiramisu', 'units': 'pc','start_qty': 25)
                ),
                'products': json_array(
                    json_object(
                        'category': 'Pizza',
                        'name': 'Margherita',
                        'price': 260,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object('name': 'Pizza Dough', 'required_qty': 1),
                            json_object('name': 'Mozzarella', 'required_qty': 180),
                            json_object('name': 'Tomato Sauce', 'required_qty': 80)
                        )
                    ),
                    json_object(
                        'category': 'Pizza',
                        'name': 'Pepperoni',
                        'price': 320,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object('name': 'Pizza Dough', 'required_qty': 1),
                            json_object('name': 'Mozzarella', 'required_qty': 180),
                            json_object('name': 'Pepperoni', 'required_qty': 90),
                            json_object('name': 'Tomato Sauce', 'required_qty': 80)
                        )
                    ),
                    json_object(
                        'category': 'Pizza',
                        'name': 'Four Cheese',
                        'price': 340,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object('name': 'Pizza Dough', 'required_qty': 1),
                            json_object('name': 'Mozzarella', 'required_qty': 220),
                            json_object('name': 'Tomato Sauce', 'required_qty': 80)
                        )
                    ),
                    json_object(
                        'category': 'Drinks',
                        'name': 'Cola 0.5L',
                        'price': 60,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object('name': 'Cola 0.5L', 'required_qty': 1)
                        )
                    ),
                    json_object(
                        'category': 'Desserts',
                        'name': 'Tiramisu',
                        'price': 140,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object('name': 'Tiramisu', 'required_qty': 1)
                        )
                    ),
                    json_object(
                        'category': 'Pizza',
                        'name': 'Extra Mozzarella',
                        'price': 40,
                        'can_order': false,
                        'product_stock_items': json_array(
                            json_object('name': 'Mozzarella', 'required_qty': 50)
                        )
                    ),
                    json_object(
                        'category': 'Pizza',
                        'name': 'Olives',
                        'price': 20,
                        'can_order': false,
                        'product_stock_items': json_array(
                            json_object('name': 'Olives', 'required_qty': 25)
                        )
                    ),
                    json_object(
                        'category': 'Pizza',
                        'name': 'Mushrooms',
                        'price': 30,
                        'can_order': false,
                        'product_stock_items': json_array(
                            json_object('name': 'Mushrooms', 'required_qty': 40)
                        )
                    ),
                    json_object(
                        'category': 'Pizza',
                        'name': 'Extra Pepperoni',
                        'price': 50,
                        'can_order': false,
                        'product_stock_items': json_array(
                            json_object('name': 'Pepperoni', 'required_qty': 40)
                        )
                    ),
                    json_object(
                        'category': 'Pizza',
                        'name': 'Jalapeño',
                        'price': 20,
                        'can_order': false,
                        'product_stock_items': json_array(
                            json_object('name': 'Jalapeño', 'required_qty': 20)
                        )
                    ),
                    json_object(
                        'category': 'Pizza',
                        'name': 'BBQ Sauce',
                        'price': 15,
                        'can_order': false,
                        'product_stock_items': json_array(
                            json_object('name': 'BBQ Sauce', 'required_qty': 20)
                        )
                    )
                ),
                'product_options': json_array(
                    json_object('product': 'Margherita', 'option': 'Extra Mozzarella', 'min': 0, 'max': 2, 'default': 0, 'price': null),
                    json_object('product': 'Margherita', 'option': 'Olives', 'min': 0, 'max': 2, 'default': 0, 'price': null),
                    json_object('product': 'Margherita', 'option': 'Mushrooms', 'min': 0, 'max': 2, 'default': 0, 'price': null),
                    json_object('product': 'Pepperoni', 'option': 'Extra Pepperoni', 'min': 0, 'max': 2, 'default': 0, 'price': null),
                    json_object('product': 'Pepperoni', 'option': 'Jalapeño', 'min': 0, 'max': 2, 'default': 0, 'price': null),
                    json_object('product': 'Pepperoni', 'option': 'BBQ Sauce', 'min': 0, 'max': 1, 'default': 0, 'price': null)
                )
            ),
--            json_object(
--                'partner_name', 'Burger Queen',
--                'description', 'Burger Restaurant',
--                'category', 'food',
--                'stock_items', json_array(
--                    json_object('name', 'Burger Bun', 'units', 'pc', 'start_qty', 180),
--                    json_object('name', 'Beef Patty', 'units', 'pc', 'start_qty', 180),
--                    json_object('name', 'Chicken Fillet', 'units', 'pc', 'start_qty', 120),
--                    json_object('name', 'Cheese Slice', 'units', 'pc', 'start_qty', 350),
--                    json_object('name', 'Bacon', 'units', 'g', 'start_qty', 20000),
--                    json_object('name', 'French Fries', 'units', 'g', 'start_qty', 60000),
--                    json_object('name', 'Cheese Sauce', 'units', 'ml', 'start_qty', 20000),
--                    json_object('name', 'BBQ Sauce', 'units', 'ml', 'start_qty', 10000),
--                    json_object('name', 'Cola 0.5L', 'units', 'pc', 'start_qty', 120),
--                    json_object('name', 'Jalapeño', 'units', 'g', 'start_qty', 5000)
--                ),
--                'products': json_array(
--                    json_object(
--                        'category', 'Burgers',
--                        'name', 'Classic Burger',
--                        'price', 220,
--                        'can_order', true,
--                        'product_stock_items', json_array(
--                            json_object('name', 'Burger Bun', 'required_qty', 1),
--                            json_object('name', 'Beef Patty', 'required_qty', 1),
--                            json_object('name', 'Cheese Slice', 'required_qty', 1)
--                        )
--                    ),
--                    json_object(
--                        'category', 'Burgers',
--                        'name', 'Double Burger',
--                        'price', 290,
--                        'can_order', true,
--                        'product_stock_items', json_array(
--                            json_object('name', 'Burger Bun', 'required_qty', 1),
--                            json_object('name', 'Beef Patty', 'required_qty', 2),
--                            json_object('name', 'Cheese Slice', 'required_qty', 2)
--                        )
--                    ),
--                    json_object(
--                        'category', 'Burgers',
--                        'name', 'Chicken Burger',
--                        'price', 210,
--                        'can_order', true,
--                        'product_stock_items', json_array(
--                            json_object('name', 'Burger Bun', 'required_qty', 1),
--                            json_object('name', 'Chicken Fillet', 'required_qty', 1),
--                            json_object('name', 'Cheese Slice', 'required_qty', 1)
--                        )
--                    ),
--                    json_object(
--                        'category', 'Fries',
--                        'name', 'French Fries',
--                        'price', 90,
--                        'can_order', true,
--                        'product_stock_items', json_array(
--                            json_object('name', 'French Fries', 'required_qty', 180)
--                        )
--                    ),
--                    json_object(
--                        'category', 'Drinks',
--                        'name', 'Cola 0.5L',
--                        'price', 60,
--                        'can_order', true,
--                        'product_stock_items', json_array(
--                            json_object('name', 'Cola 0.5L', 'required_qty', 1)
--                        )
--                    ),
--                    json_object(
--                        'category', 'Burgers',
--                        'name', 'Extra Cheese',
--                        'price', 25,
--                        'can_order', false,
--                        'product_stock_items', json_array(
--                            json_object('name', 'Cheese Slice', 'required_qty', 1)
--                        )
--                    ),
--                    json_object(
--                        'category', 'Burgers',
--                        'name', 'Bacon',
--                        'price', 35,
--                        'can_order', false,
--                        'product_stock_items', json_array(
--                            json_object('name', 'Bacon', 'required_qty', 30)
--                        )
--                    ),
--                    json_object(
--                        'category', 'Burgers',
--                        'name', 'Jalapeño',
--                        'price', 15,
--                        'can_order', false,
--                        'product_stock_items', json_array(
--                            json_object('name', 'Jalapeño', 'required_qty', 20)
--                        )
--                    ),
--                    json_object(
--                        'category', 'Burgers',
--                        'name', 'Extra Patty',
--                        'price', 90,
--                        'can_order', false,
--                        'product_stock_items', json_array(
--                            json_object('name', 'Beef Patty', 'required_qty', 1)
--                        )
--                    ),
--                    json_object(
--                        'category', 'Sauces',
--                        'name', 'Cheese Sauce',
--                        'price', 25,
--                        'can_order', false,
--                        'product_stock_items', json_array(
--                            json_object('name', 'Cheese Sauce', 'required_qty', 40)
--                        )
--                    ),
--                    json_object(
--                        'category', 'Sauces',
--                        'name', 'BBQ Sauce',
--                        'price', 20,
--                        'can_order', false,
--                        'product_stock_items', json_array(
--                            json_object('name', 'BBQ Sauce', 'required_qty', 30)
--                        )
--                    )
--                ),
--                'product_options', json_array(
--                    json_object('product', 'Classic Burger', 'option', 'Extra Cheese', 'min', 0, 'max', 2, 'default', 0, 'price', null),
--                    json_object('product', 'Classic Burger', 'option', 'Bacon', 'min', 0, 'max', 2, 'default', 0, 'price', null),
--                    json_object('product', 'Classic Burger', 'option', 'Jalapeño', 'min', 0, 'max', 2, 'default', 0, 'price', null),
--                    json_object('product', 'Double Burger', 'option', 'Extra Patty', 'min', 0, 'max', 1, 'default', 0, 'price', null),
--                    json_object('product', 'Double Burger', 'option', 'Extra Cheese', 'min', 0, 'max', 2, 'default', 0, 'price', null),
--                    json_object('product', 'French Fries', 'option', 'Cheese Sauce', 'min', 0, 'max', 1, 'default', 0, 'price', null),
--                    json_object('product', 'French Fries', 'option', 'BBQ Sauce', 'min', 0, 'max', 1, 'default', 0, 'price', null)
--                )
--            ),
            json_object(
                'partner_name': 'Fresh Market',
                'description': 'Grocery Store',
                'category': 'supermarket',
                'stock_items': json_array(
                    json_object('name': 'Bananas 1kg', 'units': 'pc', 'start_qty': 250),
                    json_object('name': 'Tomatoes 1kg', 'units': 'pc', 'start_qty': 180),
                    json_object('name': 'Milk 1L', 'units': 'pc', 'start_qty': 300),
                    json_object('name': 'Sourdough Bread', 'units': 'pc', 'start_qty': 120),
                    json_object('name': 'Orange Juice 1L', 'units': 'pc', 'start_qty': 220)
                ),
                'products': json_array(
                    json_object(
                        'category': 'Fruits & Vegetables',
                        'name': 'Bananas 1kg',
                        'price': 85,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object('name': 'Bananas 1kg', 'required_qty': 1)
                        )
                    ),
                    json_object(
                        'category': 'Fruits & Vegetables',
                        'name': 'Tomatoes 1kg',
                        'price': 120,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object('name': 'Tomatoes 1kg', 'required_qty': 1)
                        )
                    ),
                    json_object(
                        'category': 'Dairy',
                        'name': 'Milk 1L',
                        'price': 58,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object('name': 'Milk 1L', 'required_qty': 1)
                        )
                    ),
                    json_object(
                        'category': 'Bakery',
                        'name': 'Sourdough Bread',
                        'price': 65,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object('name': 'Sourdough Bread', 'required_qty': 1)
                        )
                    ),
                    json_object(
                        'category': 'Beverages',
                        'name': 'Orange Juice 1L',
                        'price': 95,
                        'can_order': true,
                        'product_stock_items': json_array(
                            json_object('name': 'Orange Juice 1L', 'required_qty': 1)
                        )
                    )
                ),
                'product_options': json_array()
            )
        ];
    BEGIN
        foreach partner in array partners loop
            WITH partner_user AS (
                SELECT u.* FROM develop.users u LEFT JOIN develop.partners p ON p.created_by = u.user_id
                WHERE p.created_by IS NULL
                LIMIT 1
            )
            INSERT INTO develop.partners (partner_id, created_by, company_name, description, category, created_at)
            SELECT
                uuidv7(),
                partner_user.user_id,
                partner ->> 'partner_name',
                partner ->> 'description',
                (partner ->> 'category')::develop.partner_category,
                partner_user.created_at
            FROM partner_user
            RETURNING * INTO created_partner;
            
            INSERT INTO develop.partner_members (user_id, partner_id, role)
            VALUES (created_partner.created_by, created_partner.partner_id, 'owner');

            INSERT INTO develop.partner_locations (location_id, partner_id, schedule, address)
            SELECT
                uuidv7(),
                created_partner.partner_id,
                '{"Monday": "09:00-23:00", "Wednesday": "09:00-23:00", "Friday": "09:00-23:00"}'::jsonb,
                jsonb_build_object('city', 'New Vegas', 'street', random(1, 50) || ' ' || (ARRAY['Oak', 'Baker', 'Market', 'Main'])[random(1,4)] || ' Street')
            FROM (
                SELECT 
                FROM generate_series(1, random(1, 2))
            );

            INSERT INTO develop.stock_items (partner_id, name, units)
            SELECT 
                created_partner.partner_id,
                si_json ->> 'name',
                si_json ->> 'units'
            FROM json_array_elements(partner -> 'stock_items') si_json;


            foreach product in array (SELECT ARRAY(SELECT json_array_elements(partner -> 'products'))) loop
                MERGE INTO develop.product_categories AS target
                USING (SELECT created_partner.partner_id AS partner_id, product ->> 'category' AS cat_name) AS source
                ON target.partner_id = source.partner_id AND target.name = source.cat_name
                WHEN MATCHED THEN
                    DO NOTHING
                WHEN NOT MATCHED THEN
                    INSERT (partner_id, name)
                    VALUES (created_partner.partner_id, product ->> 'category');

                WITH created_product AS (
                    INSERT INTO develop.products (product_id, partner_id, category_id, name, price, is_individualy_orderable, created_at)
                    VALUES (
                        uuidv7(),
                        created_partner.partner_id,
                        (SELECT category_id FROM develop.product_categories 
                            WHERE partner_id = created_partner.partner_id AND name = product ->> 'category'),
                        product ->> 'name',
                        (product ->> 'price')::numeric,
                        (product ->> 'can_order')::bool,
                        created_partner.created_at
                    )
                    RETURNING *
                )
                INSERT INTO develop.product_to_stock_items (product_id, stock_item_id, required_quantity)
                SELECT
                    (SELECT product_id FROM created_product),
                    si.item_id,
                    si_req.required_qty
                FROM (
                    SELECT
                        el ->> 'name' AS name,
                        (el ->> 'required_qty')::int AS required_qty
                    FROM json_array_elements(product -> 'product_stock_items') el
                ) si_req
                JOIN develop.stock_items si
                ON si.name = si_req.name
                WHERE si.partner_id = created_partner.partner_id;

            end loop;

            -- product_to_product_options
            INSERT INTO develop.product_to_product_options (product_id, option_for_id, min_quantity, max_quantity, default_quantity, price_override)
            SELECT
                p2.product_id,
                p1.product_id,
                prod_to_opt.min_q,
                prod_to_opt.max_q,
                prod_to_opt.default_q,
                prod_to_opt.prc
            FROM (
                SELECT
                    po_json ->> 'product' prod,
                    po_json ->> 'option' opt,
                    (po_json ->> 'min')::int min_q,
                    (po_json ->> 'max')::int max_q,
                    (po_json ->> 'default')::int default_q,
                    (po_json ->> 'price')::numeric prc
                FROM json_array_elements(partner -> 'product_options') po_json
            ) prod_to_opt
            JOIN develop.products p1 ON p1.name = prod_to_opt.prod
            JOIN develop.products p2 ON p2.name = prod_to_opt.opt
            WHERE p1.partner_id = created_partner.partner_id;
        end loop;
    END;
$$ 
LANGUAGE plpgsql;

-- promotions
INSERT INTO develop.promotions (name, activation, promo_type, discount_type, discount_value, start_at, end_at, new_customer_only, min_order_price, created_at)
WITH welcome_promo AS (
    SELECT 
        'Welcome bonus: free delivery' name,
        'automatic'::develop.promotion_activation activation, 
        'free_delivery'::develop.promotion_type promo_type, 
        NULL::develop.discount_type disc_type, 
        NULL::int disc_value, 
        current_date - 1000 start_at, 
        date'9999-12-31' end_at, 
        TRUE new_user, 
        NULL::int min_order, 
        current_date - 1000 created_at
),
buy_x_get_y_promo AS (
    SELECT 
        'Buy 2 and get 1 free' name,
        'automatic'::develop.promotion_activation activation,
        'buy_x_get_y'::develop.promotion_type promo_type,
        NULL::develop.discount_type disc_type,
        NULL::int disc_value,
        current_date - 1000 start_at, 
        date'9999-12-31' end_at, 
        FALSE new_user,
        NULL::int min_order,
        current_date - 1000 created_at
),
products_disc_promo AS (
    SELECT
        '50% off product (seasonal)' name,
        'automatic'::develop.promotion_activation activation,
        'discount'::develop.promotion_type promo_type,
        'percentage'::develop.discount_type disc_type,
        50 disc_value,
        date_trunc('month', start_date)::date start_at,
        (date_trunc('month', start_date)::date + interval'1 month')::date end_at,
        FALSE new_user,
        NULL::int min_order,
        current_date - 1000 created_at
    FROM generate_series(current_date - 1000, current_date, interval'3 month') start_date
)
SELECT * FROM welcome_promo
UNION ALL
SELECT * FROM products_disc_promo
UNION ALL
SELECT * FROM buy_x_get_y_promo;

INSERT INTO develop.promotion_to_partners (promotion_id, partner_id) 
SELECT promo.promotion_id, part.partner_id FROM develop.promotions promo
CROSS JOIN develop.partners part
WHERE promo.name = 'Welcome bonus: free delivery';

INSERT INTO develop.promotion_to_products (promotion_id, product_id)
WITH prod_cnt AS (
    SELECT count(*) cnt FROM develop.products
    WHERE is_individualy_orderable AND is_archived IS NOT TRUE
)
SELECT promo.promotion_id, prod.product_id FROM develop.promotions promo, prod_cnt
CROSS JOIN LATERAL (
    SELECT product_id FROM develop.products
    WHERE is_individualy_orderable AND is_archived IS NOT TRUE
    ORDER BY random()
    LIMIT floor(random() * (prod_cnt.cnt * 0.25) + 1)
) prod
WHERE promo.name = '50% off product (seasonal)';

DO $$
DECLARE
    bundle_reward record;
BEGIN
    FOR bundle_reward IN (
        SELECT pr.product_id bundle_product, pr2.product_id reward_product
        FROM (
            SELECT *, random(1, 100) dice 
            FROM develop.products 
            WHERE is_individualy_orderable AND is_archived IS NOT TRUE
        ) pr
        JOIN LATERAL (
            SELECT product_id, partner_id FROM develop.products
            WHERE partner_id = pr.partner_id AND is_individualy_orderable AND is_archived IS NOT TRUE
            ORDER BY random()
            LIMIT 1
        ) pr2
        ON pr.partner_id = pr2.partner_id 
        WHERE pr.dice < 50 -- TODO
    ) LOOP
        RAISE NOTICE '%', bundle_reward;
        WITH bundle AS (
            INSERT INTO develop.promotion_bundle_products (product_id, quantity)
            SELECT prod_id, 2
            FROM (VALUES(bundle_reward.bundle_product)) AS pr (prod_id)
            RETURNING *
        ),
        reward AS (
            INSERT INTO develop.promotion_reward_products (product_id, quantity)
            SELECT prod_id, 1
            FROM (VALUES(bundle_reward.reward_product)) AS pr (prod_id)
            RETURNING *
        ),
        promo AS (
            SELECT * FROM develop.promotions
            WHERE name = 'Buy 2 and get 1 free'
        )
        INSERT INTO develop.promotion_bundle_rewards (promotion_id, bundle_id, reward_id)
        SELECT promo.promotion_id, bundle.bundle_id, reward.reward_id
        FROM promo, bundle, reward;
    END LOOP;
END; $$;


INSERT INTO develop.stock_item_arrivals (item_id, location_id, arrival_date, quantity)
SELECT
    arrival.item_id,
    arrival.location_id,
    arrival.arrival_date,
    arrival.qty
FROM (
    SELECT
        loc_it.item_id,
        loc_it.location_id,
        arrival_date,
        (CASE loc_it.units 
            WHEN 'pc' THEN (random(20, 50)) / 10 * 10
            WHEN 'g' THEN (random(2000, 8000)) / 1000 * 1000
            WHEN 'ml' THEN (random(5000, 10000)) / 1000 * 1000
            ELSE 0
        END) qty
    FROM generate_series(current_date - '1 month'::interval, now(), '5 day') arrival_date
    CROSS JOIN (
        SELECT
            pl.location_id,
            si.item_id,
            si.units
        FROM develop.stock_items si
        JOIN develop.partner_locations pl
            ON si.partner_id = pl.partner_id
    ) loc_it
) arrival
WHERE arrival.qty > 0;

CREATE OR REPLACE VIEW develop.available_stock_items AS
SELECT
    itms_log.location_id,
    itms_log.item_id,
    itms_log.arrival_date + 1 AS date_from,
    lead(itms_log.arrival_date, 1, date'9999-12-31') OVER (PARTITION BY itms_log.location_id, itms_log.item_id ORDER BY itms_log.arrival_date) AS date_to,
    sum(itms_log.quantity) OVER (PARTITION BY itms_log.location_id, itms_log.item_id ORDER BY itms_log.arrival_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS available
FROM (
    SELECT
        ordered_itms.location_id,
        ordered_itms.item_id,
        ordered_itms.created_at arrival_date,
        sum(ordered_itms.it_qty) quantity
    FROM (
        SELECT
            location_id,
            item_id,
            arrival_date created_at,
            quantity it_qty
        FROM develop.stock_item_arrivals
        UNION ALL
        SELECT
            o.location_id,
            p_itms.stock_item_id item_id,
            o.created_at::date,
            -(ol.quantity * p_itms.required_quantity) it_qty
        FROM develop.orders o
        JOIN develop.order_lines ol
            ON o.order_id = ol.order_id
        JOIN develop.product_to_stock_items p_itms
            ON ol.product_id = p_itms.product_id
        UNION ALL
        SELECT
            o.location_id,
            p_itms.stock_item_id item_id,
            o.created_at::date,
            -(ol.quantity * opt.quantity * p_itms.required_quantity) it_qty
        FROM develop.orders o
        JOIN develop.order_lines ol
            ON o.order_id = ol.order_id
        JOIN develop.order_lines_to_product_options opt
            ON ol.order_line_id = opt.order_line_id
        JOIN develop.product_to_stock_items p_itms
            ON opt.product_id = p_itms.product_id
    ) ordered_itms
    GROUP BY ordered_itms.location_id, ordered_itms.item_id, ordered_itms.created_at
) itms_log;

CREATE OR REPLACE VIEW develop.available_products AS
SELECT
    DISTINCT ON (t.location_id, t.product_id, t.date_from, t.date_to)
    *
FROM (
    SELECT
        pr.partner_id,
        av_it.location_id,
        pr.product_id,
        av_it.item_id,
        av_it.date_from,
        av_it.date_to,
        floor(av_it.available / pr_si.required_quantity) available_by_item,
        pr.name,
        pr.price,
        pr.is_individualy_orderable,
        min(floor(av_it.available / pr_si.required_quantity)) OVER (PARTITION BY av_it.location_id, pr.product_id) available
    FROM develop.available_stock_items av_it
        JOIN develop.product_to_stock_items pr_si
            ON pr_si.stock_item_id = av_it.item_id
        JOIN develop.products pr
            ON pr.product_id = pr_si.product_id
    WHERE pr.is_archived IS NOT TRUE
    ORDER BY location_id, date_from
) t;

CREATE OR REPLACE VIEW develop.first_order_promo AS
SELECT customer_id, p.*
FROM develop.customers
CROSS JOIN (
    SELECT pl.partner_id, pl.location_id, p.* FROM develop.partner_locations pl
    JOIN develop.promotion_to_partners pp
        ON pl.partner_id = pp.partner_id
    JOIN develop.promotions p
        ON p.promotion_id = pp.promotion_id
) p
WHERE customer_id NOT IN (SELECT customer_id FROM develop.orders);

DO $$
DECLARE
    dDate DATE := current_date - interval'300 day';
    i INTEGER;
BEGIN
-- хай покупки щодня робить 1% від клієнтів що вже зареєструвалися
-- до 5 товарів (зробимо кількість кожного рандомно 0 .. 2, 0 відсіємо)
-- відсіємо ті яких ще немає в наявності
    WHILE dDate <= current_date LOOP
        INSERT INTO develop.orders(order_id, customer_id, location_id, address, status, delivery_fee, subtotal, total, created_at)
        SELECT
            uuidv7(),
            prep_order.customer_id,
            prep_order.loc_id,
            prep_order.address,
            'created',
            CASE WHEN first_time_promo.free_delivery THEN 0
                 ELSE (random(50, 100) / 10) * 10
            END,
            0,
            0,
            prep_order.created_at
        FROM (
            SELECT
                customer_id,
                (SELECT location_id
                 FROM develop.partner_locations
                 OFFSET floor(random() * (SELECT count(*) FROM develop.partner_locations))
                 LIMIT 1) loc_id,
                address,
                dDate::timestamp + make_time(random(0,23),random(0,59),random(0,59)) AS created_at
            FROM (
                SELECT c.customer_id, c_addr.address, random(1,100) as dice 
                FROM develop.customers c
                JOIN develop.customer_addresses c_addr
                ON c.customer_id = c_addr.customer_id
                WHERE c.created_at < dDate AND c_addr.is_default
            ) 
            WHERE dice > 50
        ) AS prep_order
        LEFT JOIN LATERAL (
            SELECT TRUE free_delivery FROM develop.first_order_promo fop
            WHERE fop.customer_id = customer_id
                AND fop.location_id = loc_id
                AND activation = 'automatic' 
                AND promo_type = 'free_delivery'
                AND dDate >= start_at AND dDate < end_at
            LIMIT 1
        ) first_time_promo
        ON TRUE;

        WITH ready_order_lines AS (
            INSERT INTO develop.order_lines(order_id, product_id, quantity, unit_price, unit_discount, final_unit_price, name, created_at)
            WITH prd_cnt AS (SELECT location_id, count(*) AS cnt FROM develop.available_products av_pr
                             WHERE dDate >= av_pr.date_from AND dDate < av_pr.date_to
                             GROUP BY av_pr.location_id),
                 orders  AS (SELECT * FROM develop.orders
                             WHERE created_at::date = dDate)
            SELECT 
                order_id, 
                tt.product_id, 
                amount, 
                price, 
                price * (coalesce(promo.discount_percentege_total, 0) / 100), 
                greatest(0, price - (price * (coalesce(promo.discount_percentege_total, 0) / 100))),
                name,
                created_at
            FROM
                (SELECT 
                    order_id, 
                    product_id, 
                    amount, 
                    available, 
                    name, 
                    price, 
                    created_at, 
                    sum(amount) OVER (PARTITION BY product_id ORDER BY order_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) as added
                 FROM (
                    SELECT
                        o.order_id,
                        o.created_at,
                        prd.product_id,
                        prd.price,
                        prd.name,
                        random(0,2) as amount,
                        prd.available
                    FROM orders o
                    CROSS JOIN LATERAL (
                        SELECT cnt FROM prd_cnt WHERE prd_cnt.location_id = o.location_id
                    ) prd_loc_cnt
                    CROSS JOIN LATERAL (
                        SELECT product_id, available, price, name, random(1, prd_loc_cnt.cnt) AS rnd 
                        FROM develop.available_products av_prd
                        WHERE av_prd.location_id = o.location_id 
                            AND av_prd.is_individualy_orderable
                            AND dDate >= av_prd.date_from AND dDate < av_prd.date_to
                    ) prd 
                 WHERE prd.rnd < 6) t
                WHERE t.amount > 0) tt
                LEFT JOIN LATERAL ( -- TODO: add fixed value discounts
                    SELECT pp.product_id, sum(p.discount_value) discount_percentege_total 
                    FROM develop.promotion_to_products pp
                    LEFT JOIN develop.promotions p
                    ON p.promotion_id = pp.promotion_id
                    WHERE pp.product_id = tt.product_id
                        AND p.activation = 'automatic'
                        AND p.promo_type = 'discount'
                        AND p.discount_type = 'percentage'
                        AND dDate >= p.start_at AND dDate < p.end_at
                        AND p.new_customer_only IS NOT TRUE
                    GROUP BY pp.product_id, p.discount_type, p.discount_value
                ) promo
                ON promo.product_id = tt.product_id
            WHERE added <= available
            RETURNING *
        )
        INSERT INTO develop.order_lines_to_product_options (order_line_id, option_for_id, product_id, quantity, price, name)
        WITH orders AS (
            SELECT * FROM develop.orders
            WHERE created_at::date = dDate
        ),
        available_opts AS (
            SELECT * FROM develop.available_products av_prd
            WHERE dDate >= av_prd.date_from AND dDate < av_prd.date_to
                AND av_prd.location_id IN (SELECT location_id FROM orders) 
        ),
        opt_cnt AS (
            SELECT location_id, count(*) AS cnt FROM available_opts av_opts
            GROUP BY av_opts.location_id
        )
        SELECT
            opts.order_line_id,
            opts.option_for_id,
            opts.product_id,
            opts.amount,
            opts.price,
            opts.name
        FROM (
            SELECT
                ol.order_line_id,
                prd_opts.option_for_id,
                prd_opts.product_id,
                av_prd.name,
                coalesce(prd_opts.price_override, av_prd.price) price,
                random(prd_opts.min_quantity, coalesce(prd_opts.max_quantity, prd_opts.default_quantity)) amount,
                random(0, loc_opt_cnt.cnt) rnd
            FROM ready_order_lines ol
            JOIN orders o
                ON ol.order_id = o.order_id
            JOIN (SELECT * FROM opt_cnt) AS loc_opt_cnt
                ON loc_opt_cnt.location_id = o.location_id
            JOIN develop.product_to_product_options prd_opts
                ON prd_opts.option_for_id = ol.product_id
            JOIN develop.available_products av_prd
                ON av_prd.product_id = prd_opts.product_id AND av_prd.location_id = o.location_id
            WHERE dDate >= av_prd.date_from AND dDate < av_prd.date_to
        ) opts
        WHERE opts.rnd BETWEEN 1 AND 3 AND amount > 0;

        

        dDate = dDate + interval'1 day';
          --COMMIT;
    END LOOP;

    DELETE FROM develop.orders 
    WHERE order_id NOT IN (SELECT order_id FROM develop.order_lines);

    WITH totals_per_order AS (
        SELECT
            o.order_id,
            sum(ol.final_unit_price * ol.quantity + coalesce(opts.total * ol.quantity, 0)) sub_total,
            sum(ol.unit_discount * ol.quantity) discount_total -- TODO: add option discount
        FROM develop.orders o
        JOIN develop.order_lines ol
            ON o.order_id = ol.order_id
        LEFT JOIN (
            SELECT order_line_id, sum(quantity * price) total FROM develop.order_lines_to_product_options
            GROUP BY order_line_id
        ) opts
            ON ol.order_line_id = opts.order_line_id
        GROUP BY o.order_id
    ),
    completed_orders AS (
        MERGE INTO develop.orders o
        USING (
            SELECT totals_per_order.*, rnd.dur delievry_duration, rnd.tips
            FROM totals_per_order
            CROSS JOIN LATERAL (
                SELECT random(10, 90) dur, random(0, 20) tips
                WHERE totals_per_order.order_id IS NOT NULL
            ) rnd
        ) t
        ON o.order_id = t.order_id
        WHEN MATCHED THEN
            UPDATE SET
                subtotal = t.sub_total,
                total = t.sub_total + o.delivery_fee + t.tips,
                products_discount_total = t.discount_total,
                tips = t.tips,
                status = 'delivered',
                delivered_at = o.created_at + (t.delievry_duration * interval'1 minute'),
                courier_rating = round(5 - ((t.delievry_duration - 10) * 4) / 80),
                order_rating = random(1, 5)
        WHEN NOT MATCHED THEN
            DO NOTHING
        RETURNING NEW.*
    )
    INSERT INTO develop.payments (order_id, payment_status, payment_method, card_last4, amount, payed_at, created_at)
    SELECT
        o.order_id,
        'paid',
        CASE rnd.num 
            WHEN 1 THEN 'credit_card'::develop.payment_method
            ELSE 'cash'::develop.payment_method
        END,
        CASE rnd.num 
            WHEN 1 THEN random(1111, 9999)
            ELSE NULL
        END,
        o.total,
        o.delivered_at,
        o.created_at
    FROM completed_orders o
    CROSS JOIN LATERAL (
        SELECT random(0, 1) num
        WHERE o.order_id IS NOT NULL
    ) rnd;

    INSERT INTO develop.order_assignments (order_id, assigned_at, courier_id)
    SELECT
        order_id, 
        created_at,
        (
            SELECT courier_id
            FROM develop.couriers
            WHERE o.order_id IS NOT NULL
            OFFSET floor(random() * (SELECT count(*) FROM develop.couriers))
            LIMIT 1
        )
    FROM develop.orders o;
END; $$;
 
        