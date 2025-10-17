#1 retrive the total number of order placed
SELECT COUNT(order_id) as 'total_order' FROM orders;
#identify the highest-price pizza

SELECT 
    pizza_types.name, pizzas.price
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id ORDER BY pizzas.price DESC LIMIT 1;
#calculate the total revenue generated from the pizza sales
SELECT 
    ROUND((order_details.quantity * pizzas.price),
            2) AS 'total sales'
FROM
    order_details
        JOIN
    pizzas ON pizzas.pizza_id = order_details.pizza_id;

#identify the most common pizza size order
SELECT 
    pizzas.size,
    COUNT(order_details.order_details_id) AS 'order_size'
FROM
    pizzas
        JOIN
    order_details ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizzas.size
ORDER BY order_size DESC LIMIT 1;
#list the top 5 most order pizza types along with quantity
#int this we have not common column name in order details and pizzatypes so we take one more table pizza
SELECT 
    pizza_types.name,
    SUM(order_details.quantity) AS 'total_quantity'
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name
ORDER BY total_quantity DESC
LIMIT 5;

#join the necessary table to find the total quantity of  each pizza category ordered.
SELECT 
    pizza_types.category,
    SUM(order_details.quantity) AS 'total_quantity'
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.category;

#determine the distribution of orders by hours of the day
SELECT hour(order_time) as 'hour', count(order_id) AS 'total_order'  FROM orders GROUP BY hour(order_time);

#join relevant table to find the category wise distribution of pizzas
SELECT category, COUNT(name) FROM pizza_types GROUP BY category;

#group the orders by date and calculate the average number of pizzas order by  per day
SELECT 
    ROUND(AVG(quantity), 0)
FROM
    (SELECT 
        orders.order_date, SUM(order_details.quantity) AS 'quantity'
    FROM
        orders
    JOIN order_details ON orders.order_id = order_details.order_id
    GROUP BY orders.order_date) AS order_quantity;
#determine the top 3 most ordered pizza types based on revenue
SELECT 
    pizza_types.name,
    SUM(order_details.quantity * pizzas.price) AS 'revenue'
FROM
    order_details
        JOIN
    pizzas ON order_details.pizza_id = pizzas.pizza_id
        JOIN
    pizza_types ON pizza_types.pizza_type_id = pizzas.pizza_type_id
    GROUP BY pizza_types.name ORDER BY revenue DESC LIMIT 3
;

#calculate the percentage contribution of each pizza type to total revenue
SELECT 
    pizza_types.category,
    round( SUM(order_details.quantity * pizzas.price) / (select round(sum(order_details.quantity *pizzas.price),2) AS 'revenue'
FROM
    order_details
        JOIN
    pizzas ON pizzas.pizza_id = order_details.pizza_id)*100,2) AS revenue
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
 JOIN order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.category
ORDER BY revenue DESC;

#analyze the cumulative revenue generated over time
SELECT order_date,SUM(revenue) over(ORDER BY order_date) as cum_revenue from
(SELECT orders.order_date, SUM(order_details.quantity*pizzas.price) AS revenue
FROM order_details JOIN pizzas
on order_details.pizza_id=pizzas.pizza_id JOIN orders ON orders.order_id=order_details.order_id
GROUP BY orders.order_date) as sales;

#determine the top 3 most ordered pizza types based on revenue for each pizza category
SELECT name,revenue FROM
(SELECT category, name, revenue, RANK() over(PARTITION BY category ORDER BY revenue DESC) AS rn FROM
(SELECT pizza_types.category,pizza_types.name, SUM((order_details.quantity) * pizzas.price) as revenue
from pizza_types JOIN pizzas ON pizza_types.pizza_type_id =pizzas.pizza_type_id
JOIN order_details on order_details.pizza_id=pizzas.pizza_id
GROUP BY pizza_types.category,pizza_types.name) as a) AS b WHERE rn<=3;
