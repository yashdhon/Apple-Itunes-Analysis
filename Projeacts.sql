show databases 

show tables
create database Tab
use Tab 

#rows in different tables
select count(*) from Customer
select count(*) from invoice

select count(*) 
from Customer 
join invoice 
on Customer.customer_id=invoice.customer_id

Customer Analytics

#Which customers have spent the most money on music?
select c.customer_id,round(sum(i.total))
from customer c
join
invoice i
on
c.customer_id=i.customer_id
group by c.customer_id
order by sum(i.total) desc
limit 5

#What is the average customer lifetime value?

WITH customer_summary AS (
  SELECT
    customer_id,
    COUNT(*) AS total_billings,
    MIN(invoice_date) AS first_billing,
    MAX(invoice_date) AS last_billing
  FROM invoice
  GROUP BY customer_id
),
customer_lifetime AS (
  SELECT
    customer_id,
    total_billings,
    TIMESTAMPDIFF(MONTH, first_billing, last_billing) + 1 AS lifespan_months,
    total_billings * 100 AS total_revenue  
  FROM customer_summary
)
SELECT 
  ROUND(AVG(total_revenue / lifespan_months), 2) AS avg_monthly_value,
  ROUND(AVG(total_revenue), 2) AS avg_total_value,
  ROUND(AVG(total_revenue), 2) AS avg_clv
FROM customer_lifetime;

#How many customers have made repeat purchases versus one-time purchases?
select c.customer_id,count(i.customer_id) 
from customer c
left join invoice i 
on c.customer_id=i.customer_id 
group by c.customer_id 

#there are no customers making one time purchase all have made repetative purchases.

#Which country generates the most revenue per customer?
select c.country,round(avg(i.total),2)
from customer c
join
invoice i
on c.customer_id=i.customer_id
group by c.country
order by avg(i.total) desc 


select c.country,sum(i.total)
from customer c
join
invoice i
on c.customer_id=i.customer_id
group by c.country
order by sum(i.total) desc 


#Which customers haven't made a purchase in the last 6 months?

select distinct(customer_id) from invoice
where year(invoice_date)=2020 and month(invoice_date)>6
order by customer_id

Sales & Revenue Analysis

#What are the monthly revenue trends for the last two years?
select year(invoice_date) from invoice 

select month(invoice_date) as month,round(avg(total),2) as sales
from invoice
where year(invoice_date) in(2019,2020)
group by month(invoice_date)


#What is the average value of an invoice (purchase)?
select avg(total) from invoice  

#How much revenue does each sales representative contribute?

select e.employee_id,sum(i.total) as money
from employee e
join
customer c
on e.employee_id=c.support_rep_id
join
invoice i
on c.customer_id=i.customer_id
group by e.employee_id 


#Which months or quarters have peak music sales? 
select month(invoice_date) as months ,sum(total) as Money
from invoice 
group by month(invoice_date)
order by sum(total) desc


#Which tracks generated the most revenue?
select i.track_id,invo.total
from invoice_line i
join
invoice invo
on i.invoice_id=invo.invoice_id
order by invo.total desc


#Which albums or playlists are most frequently included in purchases?
select p.name as playlist,count(*) as freq
from playlist p
join
playlist_track pt
on p.playlist_id=pt.playlist_id
join
invoice_line i
on pt.track_id=i.track_id
group by p.name
order by count(*) desc 



#Are there any tracks that have never been purchased?

select distinct pt.track_id
from playlist_track pt
left join
invoice_line i
on pt.track_id=i.track_id
where i.track_id is null

#What is the average price per track 


select invo.track_id,avg(i.total)
from invoice_line invo
left join invoice i
on invo.invoice_id=i.invoice_id
group by invo.track_id


 

#Which customers spends high

select c.customer_id as customer ,round(sum(i.total),2) as spending
from customer c
join invoice i
on c.customer_id=i.customer_id
group by c.customer_id
order by sum(i.total) desc

select* from employee

select * from customer


#What is the average number of customers per employee?
select support_rep_id as employee ,count(customer_id)
from customer
group by support_rep_id

#Which employee regions bring in the most revenue

select e.address,round(sum(i.total),2) as sales
from employee e
join
customer c
on e.employee_id=c.support_rep_id
join
invoice i
on c.customer_id=i.customer_id
group by e.address 

#Which employees (support representatives) are managing the highest-spending customers?

select c.support_rep_id as employee_id,c.customer_id,sum(i.total) as spendings
from customer c 
join
invoice i
on c.customer_id=i.customer_id
group by c.support_rep_id ,c.customer_id
order by sum(i.total) desc 


Geographic Trends


#Which countries or cities have the highest number of customers?
select * from customer

select country,count(country)
from customer
group by country
order by count(country) desc
limit 5

select city,count(city)
from customer
group by city
order by count(city) desc 

#How does revenue vary by region?

select c.country,round(sum(i.total),2) as money
from customer c
join
invoice i
on c.customer_id=i.customer_id
group by c.country

#Are there any underserved geographic regions (high users, low sales)?

select c.country,count(c.country) as  users ,round(sum(i.total),2) as sales
from customer c
join 
invoice i
on c.customer_id=i.customer_id
group by c.country
order by count(c.country) desc ,sum(i.total) asc 


#What is the distribution of purchase frequency per customer?
select c.customer_id,count(i.customer_id) as freq
from customer c
join invoice i
on c.customer_id=i.customer_id
group by c.customer_id

#How long is the average time between customer purchases?

WITH purchases_with_lag AS (
  SELECT 
    c.customer_id,
    i.invoice_date,
    LAG(i.invoice_date) OVER (PARTITION BY c.customer_id ORDER BY i.invoice_date) AS previous_invoice_date
  FROM customer c
  join invoice i
  on c.customer_id=i.customer_id
  
)

SELECT
  ROUND(AVG(DATEDIFF(invoice_date, previous_invoice_date)), 2) AS avg_days_between_purchases
FROM purchases_with_lag
WHERE previous_invoice_date IS NOT NULL


#What percentage of customers purchase different tracks
select c.customer_id,count(distinct(inv.track_id)) as no_of_different_tracks
from customer c
join
invoice i 
on c.customer_id=i.customer_id
join
invoice_line inv
on i.invoice_id=inv.invoice_line_id 
group by c.customer_id 

select * from genre
select * from invoice_line


#playlist names and their unit prices
select pl.name,p.playlist_id,i.unit_price
from playlist_track p
join invoice_line i
on p.track_id=i.track_id
join playlist pl
on p.playlist_id=pl.playlist_id

#state and total 


select billing_state ,round(sum(total),2)
from invoice 
group by billing_state

#country and average money
select billing_country,round(avg(total),2) as money
from invoice
group by billing_country 
order by avg(total)

#countries and bills

select billing_country as country ,count(billing_country) as visits
from invoice
group by billing_country 

#countries with max revenue

select billing_country ,count(customer_id),count(distinct(customer_id)),round(sum(total),2)
from invoice 
group by billing_country
order by sum(total) desc

select distinct billing_country,customer_id 
from invoice
order by billing_country 

 
 select * from track
 
 #What are the average prices of different types of music?
select g.name ,avg(i.unit_price)
from genre g
join track t
on g.genre_id=t.genre_id
join invoice_line i 
on t.track_id=i.track_id
group by g.name

#Which is the most popular song?

select * from track

# Who are the most popular artists?



#We want to find out the most popular music Genre for each country. 
--      We determine the most popular genre as the genre with the highest amount of purchases. 
--      Write a query that returns each country along with the top Genre. For countries where the maximum number of purchases is shared return all Genres.



select i.billing_country,t.genre_id,count(i.total)
from invoice i
join invoice_line inv
on i.invoice_id=inv.invoice_id
join track t
on inv.track_id =t.track_id
group by i.billing_country,t.genre_id
order by count(i.total) desc


#Write a query that returns the Artist name and total track count of the top 10 rock bands.
select album_id,count(track_id)
from track
group by album_id
order by count(track_id) desc
limit 10

#Write a query to return the email, first name, last name, & Genre of all Rock Music listeners. Return your list ordered alphabetically by email starting with A 


select c.email,c.first_name,c.last_name,g.name
from customer  c
join invoice i
on c.customer_id=i.customer_id
join invoice_line inv
on i.invoice_id=inv.invoice_id
join track t
on inv.track_id=t.track_id
join genre g
on t.genre_id=g.genre_id
where g.name='Rock'
order by c.email

#Who is the best customer? The customer who has spent the most money will be declared the best customer. 
select customer_id,sum(total)
from invoice 
group by customer_id
order by sum(total) desc
limit 1

#Which city has the best customers? We would like to throw a promotional Music Festival in the city we made the most money. 
--     Write a query that returns one city that has the highest sum of invoice totals. Return both the city name & sum of all invoice totals.

select billing_city ,sum(total)
from invoice
group by billing_city
order by sum(total) desc
limit 5

#What are top 3 values of total invoice?
select total from invoice 
order by total desc 
limit 3

#Who is the senior most employee based on job title?


select * from employee

select first_name,last_name from employee
where title='General Manager'


select month(invoice_date),sum(total)
from invoice 
group by month(invoice_date)
order by sum(total) desc 



select quarter(invoice_date) ,sum(total) 
from invoice
group by quarter(invoice_date) 
order by sum(total) desc


#countries and count of track_id
select i.billing_country,t.track_id,count(t.track_id)
from invoice i
join invoice_line inv
on i.invoice_id=inv.invoice_id
join track t
on inv.track_id=t.track_id
group by i.billing_country,t.track_id
order by count(track_id) desc 


# genres and total revenue and total records
select g.name ,sum(inv.total),count(inv.total)
from genre g
join track t
on g.genre_id=t.genre_id
join invoice_line i 
on t.track_id=i.track_id
join invoice inv
on i.invoice_id=inv.invoice_id
group by g.name
order by sum(inv.total) desc


#mediatype and total records
select m.name,count(inv.total)
from media_type m
join track t
on m.media_type_id=t.media_type_id
join invoice_line i
on t.track_id=i.track_id
join invoice inv
on i.invoice_id=inv.invoice_id
group by m.name

select * from media_type

#genre_id and revenue generated
select t.genre_id,sum(inv.total)
from track t
join invoice_line i
on t.track_id=i.track_id
join invoice inv
on i.invoice_id=inv.invoice_id
group by t.genre_id
order by sum(inv.total)


select billing_city,sum(total)
from invoice
group by billing_city 
order by sum(total) 

































































 







