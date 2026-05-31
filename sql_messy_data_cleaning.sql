 create database messy;
use messy;
-- COLLECT DATA INFO
select count(*) from survey;

-- ####### MAKE NEW COPIED TABLE ####
create table data_clean as 
select* from  survey;
select* from data_clean;
-- ##  count all rows  ### 
 select count(*) from data_clean;
 select count(distinct( customer_id)) from data_clean;
 
 -- ======= [1] reward and freetext column clean and update ==========
 select rewards_member ,upper(trim(rewards_member)) from data_clean;
 select freetext_response,length(freetext_response),trim(freetext_response),length(trim(freetext_response))  from data_clean;
 --     ///// safest permanent clean update /////
 set sql_safe_updates = 0;
 BEGIN;    -- @@ start @@ --
 update data_clean
 set freetext_response = trim(freetext_response),
 rewards_member = upper(trim(rewards_member));
 --  ////// verify changes //////
  select rewards_member,freetext_response
  from data_clean;
  COMMIT;  -- @@ save change @@
  ROLLBACK; -- @@ undo if needed @@
  

  -- ========= [2]service_feedback column clean ===========
  BEGIN; -- @@ start changes @@
  select distinct(service_feedback)
  from data_clean;
  
  select service_feedback,
  case when lower(service_feedback) like '%excellent%'or lower(service_feedback) like'%great%' then 'EXCELLENT'
       when lower(service_feedback) like  '%good%' then  'GOOD'
       when lower(service_feedback) like  '%average%' then 'AVERAGE'
       when lower(service_feedback) like  '%poor%' then 'POOR'
       else NULL 
   end as service_feedback_clean
   from data_clean;
   set sql_safe_updates= 0;
   -- //// permanent change //////
   update data_clean
   set service_feedback = case when lower(service_feedback) like '%excellent%'or lower(service_feedback) like'%great%' then 'EXCELLENT'
       when lower(service_feedback) like  '%good%' then  'GOOD'
       when lower(service_feedback) like  '%average%' then 'AVERAGE'
       when lower(service_feedback) like  '%poor%' then 'POOR'
       else NULL 
       end;
       -- *** CHECK UPDATES ***
	select * from data_clean;
       
	-- ======= [3] date_column data type change text to date ========
   select * from data_clean;
   desc data_clean;
	-- ////// column k ander data ka data type change /////
   select survey_date ,
   str_to_date(survey_date,'%d-%m-%Y') as survey_date_clean
   from data_clean;
   set sql_safe_updates =0;
   -- //// permanent change ////
   update data_clean
   set survey_date = str_to_date(survey_date,'%d-%m-%Y');
   -- ///// column stucture data type change /////
   alter table data_clean
   modify survey_date date; 
   -- *****check update****
  select*from data_clean;
  desc data_clean;
  
  -- ========= [4] spilt and add address column =========
  select address ,
      substring_index(address,',', 1) as street,
      substring_index(substring_index(address,',', 2),',',-1) as city,
      substring_index(address,',',-1) as state
  from data_clean;
  
  -- ///// ADD and UPDATE COLUMNS /////
  alter table data_clean 
   add column street text,
   add column city text ,
   add column state text;
  
  update data_clean
  set  street = substring_index(address,',','1') ,
       city = substring_index(substring_index(address,',','2'),',',-1),
       state = substring_index(address,',','-1');
  --- ******CHECK UPDATE ******
  select*from data_clean;
  desc data_clean;
  
  -- =========[5] show  one contact either email or phone =======
  select email, phone,
  coalesce(nullif(trim(email),''),nullif(trim(phone),''),"no contact") as prefered_contact
  from data_clean;
  -- ///// ADD and UPDATE //////
  alter table data_clean
  add column preferred_contact text;
  set sql_safe_updates = 0;
  update data_clean
  set preferred_contact =  coalesce(nullif(trim(email),''),nullif(trim(phone),''),"no contact") ;
  -- ****CHECK UPDATE******
  select*from data_clean;
  
  -- ======== [6]duplicate find and remove  by window function =======
  select * from
  (select *,count(*) over (partition by customer_id, address, survey_date, survey_time) as dup_count
  from data_clean) as dupli
  where dup_count > 1;
  -- ////surrogate key/////
  alter table data_clean
  add column survey_id bigint auto_increment primary key;
 
  select *, row_number() over (partition by customer_id, address, survey_date, survey_time order by survey_id desc ) as survey_dup
  from data_clean;
  
  -- ///// find duplicate and delete them///
  set sql_safe_updates = 0;
  with duplicates as (
   select *, row_number() over (partition by customer_id, address, survey_date, survey_time order by survey_id desc ) as survey_dup
   from data_clean)
  delete from data_clean
  where survey_id in (select survey_id from duplicates where survey_dup >1);
   select*from data_clean;
   
   -- ////// find more duplicate by excluding time column///////    
       set sql_safe_updates = 0;
  with multiple_submissions  as( 
   select *, row_number() over (partition by customer_id, address, survey_date order by survey_time desc ) as survey_submission
  from data_clean
  )
  delete from data_clean
  where survey_id in (select survey_id from multiple_submissions where survey_submission >1);
  select*from data_clean;
 
 
 -- **** FINAL CHECK *****
 select count(*) from data_clean;
 select count(distinct( customer_id)) from data_clean;
   commit; -- @@ save changes @@