-- AIM 1 - Develop a SQL database for joining clinical and lesion data
-- 1. How many lesions does each patient have?
SELECT
  t1.patient_id,
  COUNT(t2.lesion_id) AS lesion_count
FROM public.table1 t1
LEFT JOIN public.table2 t2
  ON t1.patient_id = t2.patient_id
GROUP BY t1.patient_id
ORDER BY lesion_count DESC, t1.patient_id;

-- 2. What is the distribution of lesion types across all patients?
SELECT
  t2.diagnostic AS lesion_type,
  COUNT(*)      AS lesion_count
FROM public.table2 t2
GROUP BY t2.diagnostic
ORDER BY lesion_count DESC, lesion_type;

-- 3. Which patients have biopsy-confirmed lesions, and what diagnoses do they have?
SELECT
  t2.patient_id,
  t2.lesion_id,
  t2.diagnostic,
  t2.biopsed
FROM public.table2 t2
WHERE t2.biopsed IS TRUE
ORDER BY t2.patient_id, t2.lesion_id;

-- 4. What body regions are most commonly affected by skin lesions?
SELECT
  t2.region,
  COUNT(*) AS lesion_count
FROM public.table2 t2
GROUP BY t2.region
ORDER BY lesion_count DESC, t2.region;

-- 5. How many lesions are associated with patients who have a prior history of skin cancer?
SELECT
  COUNT(t2.lesion_id) AS lesions_in_skin_cancer_history_patients
FROM public.table1 t1
JOIN public.table2 t2
  ON t1.patient_id = t2.patient_id
WHERE t1.skin_cancer_history IS TRUE;

-- AIM 2 - Identify environmental and demographic risk factors
-- 6. How does age affect the occurrence of different skin lesion diagnoses?
SELECT
  CASE
    WHEN t1.age BETWEEN 0 AND 12 THEN 'Children'
    WHEN t1.age BETWEEN 13 AND 19 THEN 'Teen'
	WHEN t1.age BETWEEN 20 AND 35 THEN 'Youth'
    ELSE 'Adult'
  END AS age_group,
  t2.diagnostic,
  COUNT(*) AS lesion_count
FROM public.table1 t1
JOIN public.table2 t2
  ON t1.patient_id = t2.patient_id
GROUP BY age_group, t2.diagnostic
ORDER BY age_group, lesion_count DESC, t2.diagnostic;

-- 7. Is there a relationship between pesticide exposure and cancerous skin lesions?
WITH labeled AS (
  SELECT
    t1.pesticide,
    t2.lesion_id,
    t2.diagnostic,
    CASE
      WHEN t2.diagnostic IN ('MEL', 'BCC', 'SCC') THEN 1
      ELSE 0
    END AS is_malignant
  FROM public.table1 t1
  JOIN public.table2 t2
    ON t1.patient_id = t2.patient_id
)
SELECT
  pesticide,
  COUNT(*) AS total_lesions,
  SUM(is_malignant) AS malignant_lesions,
  ROUND(100.0 * SUM(is_malignant) / NULLIF(COUNT(*), 0), 2) AS malignant_rate_pct
FROM labeled
GROUP BY pesticide
ORDER BY pesticide;

-- 8. Do patients with a family history of cancer have higher rates of malignant lesions?
WITH labeled AS (
  SELECT
    t1.cancer_history,
    t2.lesion_id,
    CASE
      WHEN t2.diagnostic IN ('MEL', 'BCC', 'SCC') THEN 1
      ELSE 0
    END AS is_malignant
  FROM public.table1 t1
  JOIN public.table2 t2
    ON t1.patient_id = t2.patient_id
)
SELECT
  cancer_history,
  COUNT(*) AS total_lesions,
  SUM(is_malignant) AS malignant_lesions,
  ROUND(100.0 * SUM(is_malignant) / NULLIF(COUNT(*), 0), 2) AS malignant_rate_pct
FROM labeled
GROUP BY cancer_history
ORDER BY cancer_history;

-- 9. Does gender influence the distribution of skin cancer diagnoses?
SELECT
  t1.gender,
  t2.diagnostic,
  COUNT(*) AS lesion_count
FROM public.table1 t1
JOIN public.table2 t2
  ON t1.patient_id = t2.patient_id
GROUP BY t1.gender, t2.diagnostic
ORDER BY t1.gender, lesion_count DESC, t2.diagnostic;

-- 10. Are smoking or alcohol consumption associated with higher cancer diagnosis rates?
WITH labeled AS (
  SELECT
    t1.smoke,
    t1.drink,
    t2.lesion_id,
    CASE
      WHEN t2.diagnostic IN ('MEL', 'BCC', 'SCC') THEN 1
      ELSE 0
    END AS is_malignant
  FROM public.table1 t1
  JOIN public.table2 t2
    ON t1.patient_id = t2.patient_id
)
SELECT
  smoke,
  drink,
  COUNT(*) AS total_lesions,
  SUM(is_malignant) AS malignant_lesions,
  ROUND(100.0 * SUM(is_malignant) / NULLIF(COUNT(*), 0), 2) AS malignant_rate_pct
FROM labeled
GROUP BY smoke, drink
ORDER BY smoke, drink;

-- 11. Do patients without access to piped water or sewage systems show higher cancer incidence?
WITH labeled AS (
  SELECT
    t1.has_piped_water,
    t1.has_sewage_system,
    t2.lesion_id,
    CASE
      WHEN t2.diagnostic IN ('MEL', 'BCC', 'SCC') THEN 1
      ELSE 0
    END AS is_malignant
  FROM public.table1 t1
  JOIN public.table2 t2
    ON t1.patient_id = t2.patient_id
)
SELECT
  has_piped_water,
  has_sewage_system,
  COUNT(*) AS total_lesions,
  SUM(is_malignant) AS malignant_lesions,
  ROUND(100.0 * SUM(is_malignant) / NULLIF(COUNT(*), 0), 2) AS malignant_rate_pct
FROM labeled
GROUP BY has_piped_water, has_sewage_system
ORDER BY has_piped_water, has_sewage_system;

-- AIM 3 - Analyze lesion characteristics (Cancerous vs Benign)
-- 12. What lesion characteristics are most common in cancerous lesions?(bleeding, growth, color change, elevation)
WITH malignant AS (
  SELECT *
  FROM public.table2
  WHERE diagnostic IN ('MEL', 'BCC', 'SCC')  -- adjust to your malignant labels
)
SELECT feature, COUNT(*) AS count_true
FROM (
  SELECT 'bleed'     AS feature FROM malignant WHERE bleed     IS TRUE
  UNION ALL
  SELECT 'grew'      AS feature FROM malignant WHERE grew      IS TRUE
  UNION ALL
  SELECT 'changed'   AS feature FROM malignant WHERE changed   IS TRUE
  UNION ALL
  SELECT 'elevation' AS feature FROM malignant WHERE elevation IS TRUE
) x
GROUP BY feature
ORDER BY count_true DESC, feature;

-- 13. How do average lesion diameters differ between cancerous and benign lesions?
WITH labeled AS (
  SELECT
    lesion_id,
    diagnostic,
    ((diameter_1 + diameter_2) / 2.0) AS mean_diameter,
    CASE
      WHEN diagnostic IN ('MEL', 'BCC', 'SCC') THEN 'malignant'
      ELSE 'benign'
    END AS lesion_group
  FROM public.table2
  WHERE diameter_1 IS NOT NULL AND diameter_2 IS NOT NULL
)
SELECT
  lesion_group,
  AVG(mean_diameter) AS avg_mean_diameter,
  COUNT(*) AS lesion_count
FROM labeled
GROUP BY lesion_group
ORDER BY lesion_group;

-- 14. Are lesions that have grown more likely to be malignant?
WITH labeled AS (
  SELECT
    grew,
    CASE
      WHEN diagnostic IN ('MEL', 'BCC', 'SCC') THEN 1
      ELSE 0
    END AS is_malignant
  FROM public.table2
)
SELECT
  grew,
  COUNT(*) AS total_lesions,
  SUM(is_malignant) AS malignant_lesions,
  ROUND(100.0 * SUM(is_malignant) / NULLIF(COUNT(*), 0), 2) AS malignant_rate_pct
FROM labeled
GROUP BY grew
ORDER BY grew;

-- 15. Are lesions that bleed or change in appearance more likely to be biopsy-confirmed?
SELECT
  CASE
    WHEN (bleed IS TRUE OR changed IS TRUE) THEN 'bleed_or_changed'
    ELSE 'neither'
  END AS symptom_group,
  COUNT(*) AS total_lesions,
  SUM(CASE WHEN biopsed IS TRUE THEN 1 ELSE 0 END) AS biopsy_confirmed,
  ROUND(
    100.0 * SUM(CASE WHEN biopsed IS TRUE THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0),
    2
  ) AS biopsy_rate_pct
FROM public.table2
GROUP BY symptom_group
ORDER BY symptom_group;

-- 16. Which Fitzpatrick skin types show higher rates of malignant lesions?
WITH labeled AS (
  SELECT
    fitspatrick,
    CASE
      WHEN diagnostic IN ('MEL', 'BCC', 'SCC') THEN 1
      ELSE 0
    END AS is_malignant
  FROM public.table2
  WHERE fitspatrick IS NOT NULL
)
SELECT
  fitspatrick,
  COUNT(*) AS total_lesions,
  SUM(is_malignant) AS malignant_lesions,
  ROUND(100.0 * SUM(is_malignant) / NULLIF(COUNT(*), 0), 2) AS malignant_rate_pct
FROM labeled
GROUP BY fitspatrick
ORDER BY malignant_rate_pct DESC, total_lesions DESC, fitspatrick;

-- 17. Are raised lesions more likely to be diagnosed as cancer compared to flat lesions?
WITH labeled AS (
  SELECT
    elevation,
    CASE
      WHEN diagnostic IN ('MEL', 'BCC', 'SCC') THEN 1
      ELSE 0
    END AS is_malignant
  FROM public.table2
)
SELECT
  elevation,
  COUNT(*) AS total_lesions,
  SUM(is_malignant) AS malignant_lesions,
  ROUND(100.0 * SUM(is_malignant) / NULLIF(COUNT(*), 0), 2) AS malignant_rate_pct
FROM labeled
GROUP BY elevation
ORDER BY elevation;

