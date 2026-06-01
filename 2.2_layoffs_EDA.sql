select *
from layoffs_staging2;

-- which company laid off maximun
select company, sum(total_laid_off) total_lay_off
from layoffs_staging2
group by company
order by 2 desc;

-- year-wise layoff trend
select year(`date`) as _year_, sum(total_laid_off) total_lay_off
from layoffs_staging2
group by year(`date`)
order by 1 desc;

-- Rolling total of layoff month-wise
with rolling_total as(
select substring(`date`, 1, 7) `month`, sum(total_laid_off) total_lay_off
from layoffs_staging2
where substring(`date`, 1, 7) is not null
group by `month`
order by 1)
select `month`, total_lay_off, sum(total_lay_off) over(order by `month`) rolling_total
from rolling_total;

-- Ranking within year company-wise
with company_year as(
select company, year(`date`) as years, sum(total_laid_off) as total_lay_off
from layoffs_staging2
group by company, year(`date`)
),
company_year_rank as(
select *, dense_rank() over(partition by years order by total_lay_off desc) ranking
from company_year
where years is not null
)
select *
from company_year_rank
where ranking <= 5;