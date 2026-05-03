-- ============================================================
-- BELLABEAT FITBIT DATA ANALYSIS
-- Tables: dailyactivity_merged | sleepDay_merged
-- ============================================================


-- ============================================================
-- STEP 1: DATA CLEANING — CHECK & REMOVE DUPLICATES
-- ============================================================

-- Check duplicates in daily activity
SELECT 
    Id, 
    ActivityDate, 
    COUNT(*) AS duplicate_count
FROM dailyactivity_merged
GROUP BY Id, ActivityDate
HAVING COUNT(*) > 1;

-- Check duplicates in sleep data
SELECT 
    Id, 
    SleepDay, 
    COUNT(*) AS duplicate_count
FROM sleepDay_merged
GROUP BY Id, SleepDay
HAVING COUNT(*) > 1;

-- Remove duplicates from daily activity (keep one row per Id + Date)
WITH cleaned_activity AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY Id, ActivityDate ORDER BY Id) AS row_num
    FROM dailyactivity_merged
)
SELECT * 
FROM cleaned_activity
WHERE row_num = 1;

-- Remove duplicates from sleep data (keep one row per Id + Date)
WITH cleaned_sleep AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY Id, SleepDay ORDER BY Id) AS row_num
    FROM sleepDay_merged
)
SELECT * 
FROM cleaned_sleep
WHERE row_num = 1;


-- ============================================================
-- STEP 2: DATA CLEANING — VALIDATE DATES
-- ============================================================

-- Check date range in activity table (should be realistic)
SELECT 
    MIN(ActivityDate) AS earliest_date,
    MAX(ActivityDate) AS latest_date
FROM dailyactivity_merged;

-- Check date range in sleep table
SELECT 
    MIN(SleepDay) AS earliest_date,
    MAX(SleepDay) AS latest_date
FROM sleepDay_merged;

-- Flag any suspicious rows with zero steps AND zero calories (likely bad data)
SELECT *
FROM dailyactivity_merged
WHERE TotalSteps = 0 AND Calories = 0;


-- ============================================================
-- STEP 3: JOIN — COMBINE ACTIVITY & SLEEP DATA
-- ============================================================

SELECT 
    a.Id,
    a.ActivityDate,
    a.TotalSteps,
    a.Calories,
    a.VeryActiveMinutes,
    a.FairlyActiveMinutes,
    a.LightlyActiveMinutes,
    a.SedentaryMinutes,
    s.TotalMinutesAsleep,
    s.TotalTimeInBed
FROM dailyactivity_merged AS a
LEFT JOIN sleepDay_merged AS s
    ON a.Id = s.Id 
    AND a.ActivityDate = DATE(s.SleepDay);
    -- DATE() handles cases where SleepDay includes a timestamp


-- ============================================================
-- STEP 4: INSIGHTS — AVERAGES PER PERSON
-- ============================================================

SELECT 
    a.Id,
    ROUND(AVG(a.TotalSteps), 0)            AS avg_daily_steps,
    ROUND(AVG(a.Calories), 0)              AS avg_daily_calories,
    ROUND(AVG(s.TotalMinutesAsleep), 0)    AS avg_minutes_asleep,
    ROUND(AVG(s.TotalMinutesAsleep)/60, 1) AS avg_hours_asleep
FROM dailyactivity_merged AS a
LEFT JOIN sleepDay_merged AS s
    ON a.Id = s.Id 
    AND a.ActivityDate = DATE(s.SleepDay)
GROUP BY a.Id
ORDER BY avg_daily_steps DESC;


-- ============================================================
-- STEP 5: WEEKDAY ANALYSIS — WHEN ARE PEOPLE MOST ACTIVE?
-- ============================================================

SELECT 
    DAYNAME(ActivityDate)                  AS day_of_week,
    ROUND(AVG(TotalSteps), 0)             AS avg_steps,
    ROUND(AVG(Calories), 0)               AS avg_calories,
    ROUND(AVG(VeryActiveMinutes), 1)      AS avg_very_active_mins,
    ROUND(AVG(SedentaryMinutes), 0)       AS avg_sedentary_mins,
    COUNT(DISTINCT Id)                     AS num_users
FROM dailyactivity_merged
GROUP BY DAYNAME(ActivityDate)
ORDER BY 
    FIELD(DAYNAME(ActivityDate), 
        'Monday','Tuesday','Wednesday',
        'Thursday','Friday','Saturday','Sunday');
