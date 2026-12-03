use susulan;

-- no 1
select o.order_id, b.buyer_id, o.order_date, o.status, o.subtotal
    from orders as o
join buyer as b on o.buyer_id = b.buyer_id
where o.order_date >= '2026-11-11' and o.order_date < '2026-11-12'
order by o.order_date asc ;

-- no 2
select o.order_id, o.order_id, o.order_date, o.status, o.subtotal, v.code
    from orders as o
join voucher as v on o.voucher_id = v.voucher_id
where o.order_date >= '2026-11-11' and o.order_date < '2026-11-12'
order by o.order_date asc;

-- no 3
select p.name, s.store_name, p.price, p.stock
    from product as p
join seller as s on p.seller_id = s.seller_id
where s.address like '%Surabaya' and price >= 100000 and price <= 300000;

-- no 4

select v.voucher_id, v.code, v.discount_pct, count(o.voucher_id) as times_used, (v.total_limit - count(o.voucher_id)) as remaining_quota
    from voucher as v
left join orders as o on v.voucher_id = o.voucher_id
group by v.code
order by count(o.voucher_id) desc, v.discount_pct desc;

-- no 5
select p.product_id, p.name, p.stock
from order_item as o
        join product as p on o.product_id = p.product_id
        join orders as yummy on o.order_id = yummy.order_id
        join payment as pay on yummy.order_id = pay.order_id
where pay.status = 'Paid'
order by p.stock desc;

-- no 6
select p.payment_id, p.order_id, b.name, p.method, p.amount, p.paid_at
    from orders as o
join buyer as b on o.buyer_id = b.buyer_id
right join payment as p on o.order_id = p.order_id and p.status = 'Paid' -- error here fix later lah
    where o.subtotal < (select avg(op.subtotal)
                              from orders as op)
group by p.payment_id, o.subtotal
order by o.subtotal desc, p.payment_id desc ;

-- no 7
select c.courier_id, c.name, c.vehicle_type, count(distinct o.order_id) as total_orders, sum(o.subtotal) as total_order_value
    from courier as c
join orders as o on c.courier_id = o.courier_id
    group by c.courier_id
having count(o.order_id) >= 2
order by total_orders desc ;
