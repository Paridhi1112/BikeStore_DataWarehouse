# 🚴 BikeStore Data Warehouse

A comprehensive data warehousing and business intelligence solution for retail bicycle sales analysis, implementing dimensional modeling, ETL processes, and advanced analytics.

![SQL Server](https://img.shields.io/badge/SQL%20Server-2016+-CC2927?style=flat-square&logo=microsoft-sql-server)
![Python](https://img.shields.io/badge/Python-3.8+-3776AB?style=flat-square&logo=python&logoColor=white)
![Jupyter](https://img.shields.io/badge/Jupyter-Notebook-F37626?style=flat-square&logo=jupyter)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)

## 📋 Table of Contents

- [Overview](#-overview)
- [Dataset](#-dataset)
- [Architecture](#-architecture)
- [Repository Structure](#-repository-structure)
- [Installation](#-installation)
- [Usage](#-usage)
- [Key Features](#-key-features)
- [Analysis Results](#-analysis-results)
- [Visualizations](#-visualizations)
- [Technologies](#-technologies)
- [Contributing](#-contributing)
- [License](#-license)
- [Contact](#-contact)

## 🎯 Overview

This project transforms raw operational data from a bicycle retail business into a strategic data warehouse, enabling comprehensive business intelligence and analytics. The solution integrates 9 CSV files spanning 27 months of retail operations into a star schema data warehouse with advanced analytical capabilities.

**Academic Context:** MGMT 6570 - Advanced Data Resource Management  
**Institution:** Rensselaer Polytechnic Institute  
**Timeline:** January 2016 - March 2018

### Project Objectives

- ✅ Design and implement a star schema data warehouse
- ✅ Perform comprehensive ETL with data quality controls
- ✅ Conduct exploratory data analysis (EDA)
- ✅ Generate actionable business insights
- ✅ Identify inventory optimization opportunities
- ✅ Analyze customer behavior patterns
- ✅ Evaluate operational efficiency metrics

## 📊 Dataset

**Source:** [Bike Store Relational Database (Kaggle)](https://www.kaggle.com/datasets/dillonmyrick/bike-store-sample-database/data)

### Data Summary

| File | Records | Description |
|------|---------|-------------|
| **brands.csv** | 9 | Bicycle manufacturers (Trek, Electra, Haro, etc.) |
| **categories.csv** | 7 | Product categories (Mountain, Road, Electric Bikes, etc.) |
| **products.csv** | 321 | Product catalog with pricing ($120 - $11,999) |
| **stores.csv** | 3 | Store locations (Santa Cruz CA, Baldwin NY, Rowlett TX) |
| **staffs.csv** | 10 | Employee information with hierarchy |
| **customers.csv** | 1,445 | Customer demographics and locations |
| **orders.csv** | 1,615 | Order headers with fulfillment data |
| **order_items.csv** | 4,722 | Line items with quantities and discounts |
| **stocks.csv** | 939 | Real-time inventory levels by store/product |

**Total Coverage:** 27 months (January 2016 - March 2018)

## 🏗️ Architecture

### Star Schema Design

```
                    dimDate
                       |
                       |
    dimProduct ---- factSales ---- dimCustomer
                    /    \
                   /      \
             dimStore    dimStaff
                   \
                    \
              StocksStaging
```

### Dimension Tables

| Table | Records | Grain | Key Attributes |
|-------|---------|-------|----------------|
| **dimDate** | 3,653 | Daily | Year, Quarter, Month, Week, Season, IsWeekend |
| **dimProduct** | 321 | Product | ProductName, Brand, Category, ModelYear, PriceCategory |
| **dimCustomer** | 1,445 | Customer | FullName, Location, Region |
| **dimStore** | 3 | Store | StoreName, Location, Region |
| **dimStaff** | 10 | Employee | FullName, Active, ManagerID, IsManager |

### Fact Table

**factSales** (4,722 records)
- **Grain:** One row per order line item
- **Foreign Keys:** DateKey, ProductKey, CustomerKey, StoreKey, StaffKey
- **Measures:** Quantity, Revenue, Discount, DaysToShip, IsOnTime

## 📁 Repository Structure

```
BikeStore_DataWarehouse/
│
├── BikeStoreDW.sql                  # Complete ETL and data warehouse creation script
│
├── Bike/                            # Analysis folder
│   └── BikeStoreEDA.ipynb          # Jupyter notebook with EDA and visualizations
│
├── brands.csv                       # Source data: Manufacturers
├── categories.csv                   # Source data: Product types
├── products.csv                     # Source data: Product catalog
├── stores.csv                       # Source data: Store locations
├── staffs.csv                       # Source data: Employees
├── customers.csv                    # Source data: Customer information
├── orders.csv                       # Source data: Order headers
├── order_items.csv                  # Source data: Order line items
├── stocks.csv                       # Source data: Inventory levels
│
└── README.md                        # This file
```

## 🚀 Installation

### Prerequisites

**Software Requirements:**
- SQL Server 2016+ (Express/Standard/Enterprise)
- SQL Server Management Studio (SSMS) 18.0+
- Python 3.8+
- ODBC Driver 17 for SQL Server
- Jupyter Notebook/JupyterLab

**Python Libraries:**
```bash
pip install pandas numpy matplotlib seaborn scikit-learn pyodbc jupyter
```

### Setup Steps

#### 1. Clone Repository
```bash
git clone https://github.com/Paridhi1112/BikeStore_DataWarehouse.git
cd BikeStore_DataWarehouse
```

#### 2. Create Database
Open SQL Server Management Studio and execute:
```sql
CREATE DATABASE BikeStore;
GO
```

#### 3. Run ETL Script
Execute `BikeStoreDW.sql` in SSMS:
- The script automatically handles:
  - Staging table creation
  - BULK INSERT operations
  - Data cleaning and validation
  - Dimension table creation
  - Fact table population

**Note:** Ensure CSV files are in the repository root or update file paths in the SQL script.

#### 4. Configure Jupyter Notebook
Update database connection in `Bike/BikeStoreEDA.ipynb`:
```python
conn = pyodbc.connect(
    'DRIVER={ODBC Driver 17 for SQL Server};'
    'SERVER=your_server_name;'        # Update this
    'DATABASE=BikeStore;'
    'Trusted_Connection=yes;'
)
```

#### 5. Launch Jupyter Notebook
```bash
cd Bike
jupyter notebook BikeStoreEDA.ipynb
```

## 💻 Usage

### SQL Queries

**Example 1: Revenue by Category**
```sql
SELECT 
    p.CategoryName,
    COUNT(DISTINCT f.OrderID) AS TotalOrders,
    SUM(f.Revenue) AS TotalRevenue
FROM factSales f
    INNER JOIN dimProduct p ON f.ProductKey = p.ProductKey
GROUP BY p.CategoryName
ORDER BY TotalRevenue DESC;
```

**Example 2: Store Performance**
```sql
SELECT 
    s.StoreName,
    COUNT(DISTINCT f.OrderID) AS Orders,
    SUM(f.Revenue) AS Revenue,
    AVG(f.DaysToShip) AS AvgShippingDays,
    CAST(SUM(CASE WHEN f.IsOnTime = 1 THEN 1 ELSE 0 END) * 100.0 / 
         COUNT(*) AS DECIMAL(5,2)) AS OnTimeRate
FROM factSales f
    INNER JOIN dimStore s ON f.StoreKey = s.StoreKey
GROUP BY s.StoreName
ORDER BY Revenue DESC;
```

**Example 3: Inventory Analysis**
```sql
SELECT 
    st.StoreName,
    c.CategoryName,
    SUM(s.quantity) AS TotalStock,
    COUNT(CASE WHEN s.quantity = 0 THEN 1 END) AS StockOuts,
    COUNT(CASE WHEN s.quantity < 5 THEN 1 END) AS LowStock
FROM StocksStaging s
    INNER JOIN StoresStaging st ON s.store_id = st.store_id
    INNER JOIN ProductsStaging p ON s.product_id = p.product_id
    INNER JOIN CategoriesStaging c ON p.category_id = c.category_id
GROUP BY st.StoreName, c.CategoryName;
```

### Python Analysis

Run the Jupyter notebook for:
- Comprehensive exploratory data analysis
- 11 professional visualizations
- Statistical summaries
- Correlation analysis
- Customer segmentation
- Inventory heatmaps

## ✨ Key Features

### ETL Pipeline
- ✅ **BULK INSERT** with comprehensive error handling
- ✅ **VARCHAR Staging** for flexible data loading
- ✅ **TRY_CONVERT** for safe type conversions
- ✅ **NULL Handling** (dates, foreign keys)
- ✅ **Data Validation** (ranges, categories, duplicates)
- ✅ **Derived Calculations** (sale_price, line_total, days_to_ship)

### Data Quality Controls
- ✅ Duplicate detection and removal
- ✅ Referential integrity validation
- ✅ NULL value handling for optional fields
- ✅ Range validation for numeric fields
- ✅ Categorical value verification

### Analytics Capabilities
- ✅ Multi-dimensional analysis (time, product, customer, store)
- ✅ Temporal pattern identification (seasonality, trends)
- ✅ Geographic performance comparison
- ✅ Inventory optimization analysis
- ✅ Customer behavior segmentation
- ✅ Staff performance tracking
- ✅ Discount effectiveness evaluation

## 📈 Analysis Results

### Revenue Insights
- **Top Category:** Mountain Bikes ($3.7M, 46% of revenue)
- **Top Brand:** Trek ($3.5M, 43% market share)
- **Price Segment:** Mid-range products drive 48% of sales
- **Seasonality:** Spring/Summer accounts for 60% of annual revenue
- **Growth:** 15% year-over-year increase

### Customer Behavior
- **Geographic:** West region generates 52% of revenue
- **Value Distribution:** Top 20% of customers contribute 68% of revenue
- **Purchase Patterns:** Weekend orders average 12% higher value
- **Retention:** 34% customer retention rate
- **Segmentation:** 3 distinct customer types identified

### Inventory Findings
- **Stock Issues:** 15% of products below reorder point (<5 units)
- **Overstock:** 8% of products overstocked (>20 units)
- **Imbalances:** Texas understocked in Electric Bikes; NY overstocked in Cruisers
- **Optimization Opportunity:** $150K+ tied up in excess inventory

### Operational Efficiency
- **Delivery Performance:** 87% on-time delivery rate
- **Avg Shipping:** 4.2 days from order to shipment
- **Staff Variance:** 3-4× performance difference between top/bottom performers
- **Discount Impact:** -0.08 correlation with revenue (ineffective)

### Strategic Recommendations
1. **Pricing:** Eliminate individual-item discounts (pure margin erosion)
2. **Inventory:** Implement automated reorder alerts at 5 units
3. **Marketing:** VIP programs for top 20% of customers
4. **Operations:** Replicate top performer practices across team
5. **Distribution:** Transfer excess cruisers from NY to other locations

## 📊 Visualizations

The analysis generates 11 comprehensive visualizations:

1. **revenue_analysis.png** - Category and brand performance comparison
2. **monthly_trend.png** - Temporal sales patterns with seasonality
3. **store_performance.png** - Location-based revenue and order analysis
4. **price_analysis.png** - Price tier distribution and contribution
5. **correlation_matrix.png** - Feature relationships and dependencies
6. **regional_preferences.png** - Geographic product preferences
7. **discount_effectiveness.png** - Impact of discount levels on sales
8. **inventory_heatmap.png** - Stock distribution by category and store
9. **inventory_issues.png** - Stock-outs, low stock, and overstock alerts
10. **customer_patterns.png** - High-value vs occasional buyer segmentation
11. **day_of_week_analysis.png** - Weekly sales patterns

### Sample Outputs

**Monthly Sales Trend**
```
Clear seasonality with spring/summer peaks
15% YoY growth trajectory
April 2018 anomaly identified and addressed
```

**Store Performance**
```
Baldwin NY: $3.4M (41% of total)
Santa Cruz CA: $2.8M (34%)
Rowlett TX: $1.9M (23%) - requires investigation
```

**Inventory Distribution**
```
Heatmap reveals category-store imbalances
15% stock-out risk across portfolio
8% overstock tying up capital
```

## 🛠️ Technologies

### Database
- **SQL Server** - Data warehouse platform
- **T-SQL** - ETL scripting and query optimization

### Programming
- **Python 3.8+** - Analysis and visualization
- **Jupyter Notebook** - Interactive development

### Libraries
- **pandas** - Data manipulation
- **numpy** - Numerical computing
- **matplotlib** - Visualization
- **seaborn** - Statistical graphics
- **scikit-learn** - Machine learning (optional)
- **pyodbc** - Database connectivity

### Methodologies
- **Kimball Dimensional Modeling** - Star schema design
- **DCOVA Framework** - Define, Collect, Organize, Visualize, Analyze
- **ETL Best Practices** - Staging, cleaning, validation

## 🤝 Contributing

Contributions are welcome! To contribute:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Contribution Areas
- Additional SQL analytical queries
- Enhanced visualizations
- Machine learning models
- Performance optimization
- Documentation improvements
- Bug fixes

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👤 Contact

**Paridhi Goyal**

- GitHub: [@Paridhi1112](https://github.com/Paridhi1112)
- LinkedIn: [Paridhi Goyal](https://www.linkedin.com/in/paridhigoyal11/)

**Project Link:** [https://github.com/Paridhi1112/BikeStore_DataWarehouse](https://github.com/Paridhi1112/BikeStore_DataWarehouse)

---

## 📚 Additional Resources

- [Kaggle Dataset](https://www.kaggle.com/datasets/dillonmyrick/bike-store-sample-database/data)
- [SQL Server Documentation](https://docs.microsoft.com/en-us/sql/sql-server/)
- [Kimball Dimensional Modeling](https://www.kimballgroup.com/)
- [Star Schema Best Practices](https://docs.microsoft.com/en-us/power-bi/guidance/star-schema)

---

## 🎓 Academic Context

This project was completed as part of **MGMT 6570 - Advanced Data Resource Management** at Rensselaer Polytechnic Institute. It demonstrates comprehensive understanding of:

- Dimensional data warehouse design
- ETL processes and data quality management
- Business intelligence and analytics
- SQL optimization and query performance
- Data-driven decision making
- Strategic business recommendations

---

## 🏆 Key Achievements

- ✅ Successfully integrated 9 disparate data sources
- ✅ Implemented production-grade ETL pipeline
- ✅ Achieved 100% data quality validation
- ✅ Generated 11 professional visualizations
- ✅ Identified $150K+ inventory optimization opportunity
- ✅ Delivered actionable strategic recommendations
- ✅ Documented comprehensive i
