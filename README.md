# Relational-SQL-Analysis-of-Skin-Cancer-Risk

This project applies relational SQL analysis to a structured dermatological dataset to identify factors associated with malignant skin lesions. Patient-level demographic and clinical data were integrated with lesion-level characteristics using PostgreSQL.




Design and query a relational database to evaluate demographic, environmental, and lesion-specific predictors of malignancy.



\## Methodology

\- Built a relational schema linking `Patient\_Info` and `Lesion\_Info`

\- Performed `INNER JOIN` operations on `patient\_id`

\- Applied aggregation functions (`COUNT`, `AVG`, `GROUP BY`)

\- Used `CASE` statements for lesion classification

\- Conducted percentage-based comparisons of malignant vs. benign lesions



\## Key Findings

\- Malignancy risk increases significantly with age  

\- Lesion growth, size, and elevation are strong predictors of cancer  

\- Raised, bleeding, and changing lesions are highly associated with biopsy confirmation  

\- Sun-exposed anatomical regions show higher lesion prevalence  

\- Clinical characteristics demonstrate stronger predictive value than lifestyle factors  



\## Repository Contents

\- `Skin\_Cancer\_Project.pdf` – Full project analysis and findings  

\- `Skin\_Cancer\_SQL\_Query.sql` – SQL queries used in the analysis  

\- `Skin\_Cancer\_Dataset` – Dataset used for relational modeling  



\## Tools \& Technologies

\- PostgreSQL (pgAdmin 4)

\- Relational database design

\- SQL aggregation and classification techniques

