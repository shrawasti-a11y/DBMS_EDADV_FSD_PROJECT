# HealthLens: India Health Financing Explorer

Integrated semester project (FSD I, DBMS, EDA and DV).

**Team:** Saniya Mehraj Jamil Sayyed (SCFU125098) and Shrawasti Vijay Dhole (SCFU125074) · B.Tech CSE · Semester 3

**Live site:** add the GitHub Pages link here after deployment

## What this project does
Studies district-level NFHS-4 and NFHS-5 data on health insurance coverage and out-of-pocket delivery costs.

| Part | What is in it |
|---|---|
| `EDA_project.ipynb`, CSV | `EDA_project.ipynb` (Colab/Jupyter notebook) and the dataset CSV |
| `schema.sql`, `data.sql`, `queries.sql` | `schema.sql`, `data.sql`, `queries.sql` (MySQL 8) |
| 4 HTML pages, `style.css`, `tailwind.css`, `main.js`, `data.js`, `chart.umd.js`, `er-diagram.svg` | The website: 4 HTML pages, Tailwind and custom CSS, JavaScript, ER diagram image |

## How the parts connect
`nfhs_district_health_long.csv` -> cleaned and explored in Colab (EDA) -> loaded into 6 normalised MySQL tables (DBMS) -> query results and chart data shown on the website (FSD).

## Run the database
`mysql -u root -p < dbms/schema.sql` then `mysql -u root -p < dbms/data.sql`

## Screenshots
Add screenshots of the Home, Database and Analysis pages here.

## Data source
India District-Level Health & Nutrition Statistics (Kaggle), original source NFHS-4/5, IIPS and MoHFW.
