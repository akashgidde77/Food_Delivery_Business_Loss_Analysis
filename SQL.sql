CREATE DATABASE IF NOT EXISTS food_project;
USE food_project;


-- Q: Is the business making money or losing it?
-- I add order profit and then remove wastage and expiry cost.
SELECT
  SUM(CASE WHEN Order_Status = 'Delivered' THEN Order_Value - Discount - Refund ELSE 0 END) AS revenue,
  SUM(CASE WHEN Order_Status = 'Delivered' THEN Order_Value - Discount - Refund ELSE 0 END)
    - SUM(Food_Cost + Packaging_Cost + Commission)
    - SUM(Wastage_Cost + Expiry_Cost) AS profit_after_losses
FROM food_data;

-- Q: Which dishes lose money?
-- I find profit for every dish and show the worst one first.
SELECT Dish,
  SUM(CASE WHEN Order_Status = 'Delivered' THEN Order_Value - Discount - Refund ELSE 0 END
      - Food_Cost - Packaging_Cost - Commission) AS profit
FROM food_data
WHERE Record_Type = 'Order'
GROUP BY Dish
ORDER BY profit;

-- Q: On which day do I waste the most food?
-- I add wastage cost and weight for each day name.
SELECT DAYNAME(Date) AS day_name,
  SUM(Wastage_Cost) AS wastage_cost,
  ROUND(SUM(Wastage_Kg), 1) AS wastage_kg
FROM food_data
WHERE Record_Type = 'Wastage'
GROUP BY DAYNAME(Date)
ORDER BY wastage_cost DESC;

-- Q: At what time is delivery slow?
-- I compare average prep time and delivery time for every hour.
SELECT HOUR(Time) AS order_hour,
  ROUND(AVG(Prep_Time_Min), 1) AS avg_prep,
  ROUND(AVG(Delivery_Time_Min), 1) AS avg_delivery
FROM food_data
WHERE Record_Type = 'Order' AND Order_Status = 'Delivered'
GROUP BY HOUR(Time)
ORDER BY order_hour;

-- Q: Why do orders get cancelled?
-- I count each reason and find its share.
SELECT Cancel_Reason,
  COUNT(*) AS cancelled_orders,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS share_percent
FROM food_data
WHERE Order_Status = 'Cancelled'
GROUP BY Cancel_Reason
ORDER BY cancelled_orders DESC;

-- Q: Which ingredient expires the most?
-- I add expiry cost for each ingredient.
SELECT Ingredient, SUM(Expiry_Cost) AS expiry_cost
FROM food_data
WHERE Record_Type = 'Expiry'
GROUP BY Ingredient
ORDER BY expiry_cost DESC;

-- Q: Does a bigger discount reduce my margin?
-- I divide total profit by total revenue for each discount level.
SELECT Discount_Percent,
  COUNT(*) AS orders_count,
  ROUND(SUM(CASE WHEN Order_Status = 'Delivered' THEN Order_Value - Discount - Refund ELSE 0 END
          - Food_Cost - Packaging_Cost - Commission) * 100.0
        / SUM(CASE WHEN Order_Status = 'Delivered' THEN Order_Value - Discount - Refund ELSE 0 END), 2) AS margin_percent
FROM food_data
WHERE Record_Type = 'Order'
GROUP BY Discount_Percent
ORDER BY Discount_Percent;