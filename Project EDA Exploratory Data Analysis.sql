-- EDA Exploratory Data Analysis

-- Here we are jsut going to explore the data and find trends or patterns or anything interesting like outliers

-- normally when you start the EDA process you have some idea of what you're looking for

-- with this info we are just going to look around and see what we find!

SELECT * 
FROM world_layoffs.layoffs_staging2;

SELECT * 
FROM world_layoffs.layoffs_staging2;

-- EASIER QUERIES

SELECT MAX(total_laid_off)
FROM world_layoffs.layoffs_staging2;

-- Looking at Percentage to see how big these layoffs were
SELECT MAX(percentage_laid_off),  MIN(percentage_laid_off)
FROM world_layoffs.layoffs_staging2
WHERE  percentage_laid_off IS NOT NULL;

-- Which companies had 1 which is basically 100 percent of they company laid off
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE  percentage_laid_off = 1;
-- these are mostly startups it looks like who all went out of business during this time

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE  percentage_laid_off = 1
Order by total_laid_off Desc;

-- if we order by funcs_raised_millions we can see how big some of these companies were
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE  percentage_laid_off = 1
Order by funds_raised_millions DESC;
-- BritishVolt looks like an EV company, Quibi! I recognize that company - wow raised like 2 billion dollars and went under - ouch

-- SUM of the The Total laid off.
Select company, SUM(total_laid_off)
From world_layoffs.layoffs_staging2
Group By company
Order By 2 Desc;
 -- Amazon and google have the most of the total of laid off.

-- What date start and end the laid off.
Select Min(`date`), Max(`date`)
From world_layoffs.layoffs_staging2;

-- What Industry has the most laid off.
Select industry, Sum(total_laid_off)
From  world_layoffs.layoffs_staging2
Group By industry
Order by 2 Desc;
-- As we can see the consumer, retail, other and transportation have the most of laid off.

-- Now we can see by country
Select country, Sum(total_laid_off)
From  world_layoffs.layoffs_staging2
Group By country
Order by 2 Desc;
-- United States and India are on the top with the number of laid off.

-- Now we can look by the year?
Select year(`date`), Sum(total_laid_off)
From  world_layoffs.layoffs_staging2
Group By year(`date`)
Order by 1 Desc;
-- We can see that the year of 2022 had the most of laid off.

-- We can also see the stage of the company.
Select stage, Sum(total_laid_off)
From  world_layoffs.layoffs_staging2
Group By stage
Order by 2 Desc;
--  We have unknown on the top, follows by sereries J and I.


-- Companies with the most Total Layoffs
SELECT company, SUM(total_laid_off)
FROM world_layoffs.layoffs_staging2
GROUP BY company
ORDER BY 2 DESC
LIMIT 10;

-- by location
SELECT location, SUM(total_laid_off)
FROM world_layoffs.layoffs_staging2
GROUP BY location
ORDER BY 2 DESC
LIMIT 10;




-- TOUGHER QUERIES------------------------------------------------------------------------------------------------------------------------------------

-- Earlier we looked at Companies with the most Layoffs. Now let's look at that per year. It's a little more difficult.
-- We will look at 

Select company, SUM(total_laid_off)
From world_layoffs.layoffs_staging2
Group By company
Order By 2 Desc;

SELECT company, YEAR(`date`), SUM(total_laid_off)
From world_layoffs.layoffs_staging2
GROUP BY company, YEAR(`date`)
ORDER BY 3 DESC;

WITH Company_Year AS 
(
  SELECT company, YEAR(`date`) AS years, SUM(total_laid_off) AS total_laid_off
  FROM world_layoffs.layoffs_staging2
  GROUP BY company, YEAR(`date`)
)
, Company_Year_Rank AS (
  SELECT company, years, total_laid_off, DENSE_RANK() OVER (PARTITION BY years ORDER BY total_laid_off DESC) AS ranking
  FROM Company_Year
)
SELECT company, years, total_laid_off, ranking
FROM Company_Year_Rank
WHERE ranking >= 5
AND years IS NOT NULL
ORDER BY years ASC, total_laid_off DESC;




-- Rolling Total of Layoffs Per Month
SELECT SUBSTRING(date,1,7) as dates, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY dates
ORDER BY dates ASC;

-- now use it in a CTE so we can query off of it
WITH DATE_CTE AS 
(
SELECT SUBSTRING(date,1,7) as dates, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY dates
ORDER BY dates ASC
)
SELECT dates, SUM(total_laid_off) OVER (ORDER BY dates ASC) as rolling_total_layoffs
FROM DATE_CTE
ORDER BY dates ASC;


