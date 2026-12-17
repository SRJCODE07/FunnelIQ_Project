create database if not exists unneliq;
use unneliq;

Create Table Website_events (
event_id varchar(20) primary key not null,
event_timestamp datetime not null,
event_date Date not null,
session_id varchar (20) not null,
visitor_id varchar (20) not null,
device_type varchar(20),
traffic_source varchar(50),
marketing_campaign varchar(50),
country varchar(50),
region varchar(30),
event_name varchar(50),
page_type varchar(50),
product_category varchar(50),
product_id varchar(50),
order_id varchar(50),
purchase_amount_usd decimal(10, 2),
items_purchased int
);

Alter table WebsIte_events
modify column purchase_amount_usd varchar(20),
modify column items_purchased varchar(20);

select * from Website_events;


truncate table	Website_events;
SET GLOBAL local_infile = 1;
LOAD DATA LOCAL INFILE 'C:\Users\Shubham\OneDrive\Desktop\saurabh\Data\Work_On\cleaned_website_events.csv'
INTO TABLE Website_events
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

select
	count(*) as Total_Rows,
    count(distinct session_id) as Total_Session,
    count(purchase_amount_usd) as Complete_Order,
    round(sum(purchase_amount_usd),2) as Total_Revenue_Usd,
    round(Avg(purchase_amount_usd),2) as Avg_order_value_usd
    From website_events;
    
    
   
