
-- creating schema
CREATE SCHEMA `layoffs_project`;

-- viewing the loaded dataset
select *
from layoffs_project;

-- counting the number of rows in dataset
select count(*)
from layoffs_project;

-- checking the datatype of columns
describe layoffs_project;

-- creating a table so original data remains intact
create table layoffs_staging
like layoffs_project;

-- viewing the newly created table
select *
from layoffs_staging;

-- inserting the data into staging table from original table and viewing it
insert into layoffs_staging
select * from layoffs_project;
select *
from layoffs_staging;

# checking for duplicate rows
with duplicate_cte as(
select *, row_number() over(partition by company, location, total_laid_off, industry, source, funds_raised) as row_num
from layoffs_staging)
select *
from duplicate_cte
where row_num > 1;

-- creating another table as data can't be updated from the table
CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `total_laid_off` text,
  `date` text,
  `percentage_laid_off` text,
  `industry` text,
  `source` text,
  `stage` text,
  `funds_raised` int DEFAULT NULL,
  `country` text,
  `date_added` text,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- viewing the newly created table(to update data)
select *
from layoffs_staging2;

-- inserting data in newly created table
insert into layoffs_staging2
select *, row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, funds_raised, country, date_added) 
as row_num
from layoffs_staging;

select *
from layoffs_staging2;

-- checking the rows which are duplicate (row_num > 1)
select *
from layoffs_staging2
where row_num > 1;

-- deleting duplicate rows
delete from layoffs_staging2
where row_num > 1;

-- deleting the 'row_num' column, used to identify duplicates
alter table layoffs_staging2
drop column row_num;

select *
from layoffs_staging2;


# Standardizing the data
select company, trim(company)
from layoffs_stsging2;
select company, trim(company)
from layoffs_staging2;

select *
from layoffs_staging2;

# handling NULL and blank values in cilumns
select *
from layoffs_staging2
where industry IS NULL or industry = '';

select *
from layoffs_staging2
where company = 'Appsmith';

update layoffs_staging2
set industry = 'Tech'
where company = 'Appsmith' 
and industry is null or industry = '';

select *
from layoffs_staging2
where company = 'Appsmith';

select *
from layoffs_staging2
where industry is null or industry = '';

select *
from layoffs_staging2;

# Standardizing location column
select location, trim(location)
from layoffs_staging2;

select *
from layoffs_staging2;

# updating table with previously made changes
update layoffs_staging2
set location = trim(location);
update layoffs_staging2
set company = trim(company);

update layoffs_staging2
set `date` = str_to_date(`date`, '%m/%d/%Y');
update layoffs_staging2
set date_added = str_to_date(date_added, '%m/%d/%Y');

select *
from layoffs_staging2;

-- changing the data-type of date and date_added column
alter table layoffs_staging2
modify column `date` DATE;
alter table layoffs_staging2
modify column `date_added` DATE;

select *
from layoffs_staging2;

-- standardizing the country column
update layoffs_staging2
set country = trim(country);

-- checking blank columns- total_laid_off, percentage_laid_off, faised_funds
select total_laid_off, percentage_laid_off, funds_raised
from layoffs_staging2
where total_laid_off = '' or percentage_laid_off = '' or funds_raised = '';


-- changing the blank columns to NULL
update layoffs_staging2
set percentage_laid_off = NULL
where percentage_laid_off = '';

update layoffs_staging2
set total_laid_off = NULL
where total_laid_off = '';

update layoffs_staging2
set funds_raised = NULL
where funds_raised = '';

-- checking where total_laid_off & percentage_lais_off is NULL, as they are of no use
select *
from layoffs_staging2
where total_laid_off IS NULL 
and percentage_laid_off IS NULL;

-- deleting total_laid_off & percentage_laid_off where NULL
delete from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

-- viewing the table, checking whether it's clean or not
select *
from layoffs_staging2;

-- counting the number of rows in cleaned table
select count(*)
from layoffs_staging2;

-- altering the datatype of total_laid_off & percentage_laid_off to INT and DECIMAL respectively
alter table layoffs_staging2
modify column total_laid_off int;
alter table layoffs_staging2
modify column percentage_laid_off decimal(5,2);

-- viewing the cleaned table
select *
from layoffs_staging2;



