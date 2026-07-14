-- Top-selling products
SELECT name product, count(*) orders, sum(quantity) sold_qty, sum(final_unit_price * quantity) revenue
FROM develop.order_lines
GROUP BY product_id, name;

-- Partner sales report
SELECT part.company_name partner, part.description, count(*) orders, sum(p.amount) revenue, floor(avg(p.amount)) avg_order
FROM develop.orders o
JOIN develop.payments p
    ON o.order_id = p.order_id
JOIN develop.partner_locations pl
    ON pl.location_id = o.location_id
JOIN develop.partners part
    ON part.partner_id = pl.partner_id
GROUP BY part.company_name, part.description;

-- Most popular partner categories
SELECT part.category, sum(ol.quantity) sold_qty, sum(final_unit_price * quantity) revenue 
FROM develop.order_lines ol
JOIN develop.orders o
    ON o.order_id = ol.order_id
JOIN develop.payments pay
    ON o.order_id = pay.order_id
JOIN develop.partner_locations pl
    ON pl.location_id = o.location_id
JOIN develop.partners part
    ON part.partner_id = pl.partner_id
GROUP BY part.category
ORDER BY sold_qty DESC;

-- Most popular product categories
SELECT cat.name, sum(ol.quantity) sold_qty, sum(final_unit_price * quantity) revenue 
FROM develop.order_lines ol
JOIN develop.orders o
    ON o.order_id = ol.order_id
JOIN develop.payments pay
    ON o.order_id = pay.order_id
JOIN develop.products prod
    ON prod.product_id = ol.product_id
JOIN develop.product_categories cat
    ON prod.category_id = cat.category_id
GROUP BY cat.name
ORDER BY sold_qty DESC;

-- Customer statistics
SELECT 
    c.name customer, 
    count(*) orders, 
    sum(pay.amount) spent, 
    dense_rank() OVER (ORDER BY count(*) DESC) orders_top, 
    dense_rank() OVER (ORDER BY sum(pay.amount) DESC) spent_top
FROM develop.payments pay
JOIN develop.orders o
    ON o.order_id = pay.order_id
JOIN develop.customers c
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id;

-- Courier performance
SELECT 
    c.first_name || ' ' || c.last_name courier, 
    count(*) deliveries, 
    max(o.delivered_at - oas.assigned_at) max_delivery_time,
    min(o.delivered_at - oas.assigned_at) min_delivery_time,
    date_trunc('seconds', avg(o.delivered_at - oas.assigned_at)) avg_delivery_time,
    sum(o.tips) total_tips
FROM develop.orders o
JOIN develop.order_assignments oas
    ON oas.order_id = o.order_id
JOIN develop.couriers c
    ON c.courier_id = oas.courier_id
WHERE o.status = 'delivered' AND oas.unassigned_at IS NULL
GROUP BY c.first_name || ' ' || c.last_name
ORDER BY deliveries DESC;
