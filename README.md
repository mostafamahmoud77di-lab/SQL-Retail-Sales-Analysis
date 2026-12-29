# 🗄️ Retail Sales Analysis — SQL Server & Power BI

An end-to-end **retail sales analytics project** built with **SQL Server** and **Microsoft Power BI**. Starting from a raw staging table (`Central data`), the project normalizes the database into a relational schema (**10 dimension & fact tables** with Primary and Foreign Keys), executes **13 analytical SQL queries** to uncover profitability and discount insights, and visualizes the findings in an interactive **Power BI** dashboard.

---

## 🖼️ Dashboard Preview

![Overview Dashboard](screenshots/01-overview-dashboard.png)

---

## 📊 Executive Snapshot (Key KPIs)
* **Total Orders:** 1.2K (1,175 orders across shipping modes)
* **Total Sales:** $499.98K
* **Total Profit:** $39.71K
* **Avg Discount:** 24.04%
* **Profit Margin:** 7.94%

---

## 🏗️ Database Architecture (SQL Server)
The raw staging table (`dbo.[Central data]`) was cleaned (`NULL` sales replaced with `0`) and normalized into a relational schema inside **`SuperstoreDB`**:
* **Dimension Tables:** `Segments`, `ShipModes`, `Categories`, `SubCategories`, `States`, `Locations`, `Customers`, `Products`, `Orders`
* **Fact Table:** `FactSales` (`RowID`, `OrderID`, `ProductKey`, `Sales`, `Quantity`, `Discount`, `Profit`)
* **Validation Check:** Automated row-count and financial reconciliation between staging and fact tables.

---

## 🧮 Analytical SQL Queries (13 Queries)
The SQL script (`sql/retail_sales_analysis.sql`) covers:
1. **Overall Company KPIs** (orders, customers, units sold, sales, profit, average discount)
2. **Sales & Profit by State** (`JOIN`, `GROUP BY`)
3. **Loss-Making States** (`HAVING SUM(Profit) < 0`)
4. **Top 10 Most Profitable Cities**
5. **Customer Segment Performance** (including Profit Margin %)
6. **Monthly Sales & Profit Trends**
7. **Average Profit & Discount by Category**
8. **Sub-Category Profitability Breakdown**
9. **Shipping Performance by Ship Mode** (`DATEDIFF`)
10. **Product Profit Classification** (`CASE` statement: High / Medium / Low or Loss)
11. **Discount Level Impact on Profit** (`CASE` statement: 0%, 1–20%, 21–40%, >40%)
12. **Above-Average Profit Products** (Nested Subquery)
13. **Below-Average Sales States** (Nested Subquery)

---

## 🔍 Key Business Insights
* **Customer Segment Dominance:** **Consumer** generates the highest sales (**$251.46K**), followed by **Corporate** (**$157.35K**) and **Home Office** (**$91.18K**).
* **Category Profitability Split:** **Technology** leads profit (**$34K**) and **Office Supplies** adds **$9K**, while **Furniture** records a net loss (**-$3K**).
* **State-Level Outliers:** **Michigan** (**$24K**) and **Indiana** (**$18K**) lead profitability, whereas **Texas** (**-$26K**) and **Illinois** (**-$13K**) generate the largest losses.
* **Shipping Mode Mix:** **Standard Class** handles the majority of orders (**60.85%**), followed by **Second Class** (**19.06%**), **First Class** (**14.81%**), and **Same Day** (**5.28%**).
* **Seasonality:** Sales peak strongly in **September** (**$76K**), **December** (**$73K**), and **November** (**$64K**), with profit peaking in **October** (**$13K**) and **December** (**$11K**).

---

## 🛠️ Tools & Skills Demonstrated
* **SQL Server (T-SQL):** Data Cleaning, Database Normalization (PK/FK), ETL Inserts, `JOIN`s, `HAVING`, `CASE` Statements, Nested Subqueries, `DATEDIFF`
* **Microsoft Power BI Desktop:** Data Modeling, DAX Measures, Executive KPI Dashboarding
* **Data Analysis & Storytelling**

---

## 📁 Repository Contents
* `sql/` — Full SQL Server script (`retail_sales_analysis.sql`) covering schema creation, ETL, validation, and 13 analytical queries
* `data/` — Power BI report file (`.pbix`) and dataset file(s)
* `screenshots/` — Preview image of the dashboard (`01-overview-dashboard.png`)

---

## 🚀 How to Use
1. Open `sql/retail_sales_analysis.sql` in **SQL Server Management Studio (SSMS)** to review or execute the schema setup and analytical queries against `SuperstoreDB`.
2. Download the `.pbix` file from the `data/` folder and open it in **Power BI Desktop** to interact with the dashboard.
