l# olist-ecommerce-logistics-analysis
# 🇧🇷 Olist E-Commerce Logistics, Freight Cost & Customer Satisfaction Analysis

## 📌 Project Overview
An end-to-end data analytics case study examining **99,441 orders** from the Brazilian E-Commerce Public Dataset by Olist. Using **Google BigQuery (SQL)** and **Tableau Public**, this project investigates the root causes of delivery delays, high freight cost burdens, and declining customer review scores across Brazilian states.

---

## 📊 Interactive Dashboards (Tableau Public)
Explore the visual findings through four interactive dashboards:
1. **[Distance Hurts: Freight Cost & Delay Impact](https://public.tableau.com/app/profile/lubna.gh3095/viz/DistanceHurts/Dashboard1?publish=yes)** — Inter-state vs. intra-state shipping cost and delay comparison.
2. **[Delay Kills Rating: Delivery Time vs. Review Score](https://public.tableau.com/app/profile/lubna.gh3095/viz/Book2_17963189342190/DelayKillsRating?publish=yes)** — Customer satisfaction breakdown across on-time, 1–3 day late, and +3 day late deliveries.
3. **[Olist Performance & Logistics Overview](https://public.tableau.com/app/profile/lubna.gh3095/viz/Book3_17963200158430/Dashboard3?publish=yes)** — Key operational KPIs and regional performance metrics.
4. **[Customers Distribution by State](https://public.tableau.com/app/profile/lubna.gh3095/viz/Book4_17963206800090/CustomersDistributionbyState?publish=yes)** — Geographic customer concentration across Brazil.

---

## 🔍 Key Analytical Findings

### 1. Data Scope & Geographic Concentration Risk
* Filtered **96,478 delivered orders** (~97% of the dataset) to ensure accurate shipping and review metrics.
* **São Paulo (SP)** accounts for **42%+ of total customers** (41,746 customers), followed by RJ (12,852) and MG (11,635), creating a high geographic concentration risk.

### 2. Product Category Performance
* Isolated single-item orders (`HAVING COUNT(product_id) = 1`) with >500 sales to prevent multi-item review bias and small-sample distortion:
  * **Top-Selling Category:** Health & Beauty (`beleza_saude`) — 8,150 orders (Avg. Score: **4.22**).
  * **Highest-Rated Category:** Luggage & Accessories (`malas_acessorios`) — Avg. Score: **4.35** (964 orders).
  * **Lowest-Rated Category:** Office Furniture (`moveis_escritorio`) — Avg. Score: **3.75** (1,029 orders).

### 3. Delivery Delays Are the Primary Driver of Low Ratings
* **On-Time Deliveries (89,944 orders):** Avg. Review Score = **4.29 / 5.00**
* **Late Deliveries (6,409 orders):** Avg. Review Score = **2.27 / 5.00** (-47% drop)
* **The 3-Day Breaking Point:**
  * **1–3 Days Late:** Score drops by 1 full point to **3.29**
  * **>3 Days Late:** Score collapses to **1.86** (-56% satisfaction loss)

### 4. Root Cause of Delays in Northern & Northeastern States (AL & MA)
* Avoided the "negative average delay trap" (early deliveries masking late ones) by calculating exact late percentages (`COUNTIF(delay_day > 0)`).
* **Alagoas (AL)** and **Maranhão (MA)** experience delay rates **3x higher** than the national average (~6.6%), driven by a **Supply Chain Coverage Gap**:
  * **AL:** **100%** of orders come from out-of-state sellers → **24.12%** item delay rate.
  * **MA:** **98.12%** of orders come from out-of-state sellers → **19.87%** item delay rate.

### 5. The Double Burden: Higher Freight Costs + Longer Delays
* **Intra-State (Same State — 40,756 items):** Avg. Freight = **R$ 13.46** (**12.91%** of product price).
* **Inter-State (Different State — 71,894 items):** Avg. Freight = **R$ 23.69** (**18.23%** of product price) — **76% more expensive**.
* In underserved states like **MA, SE, and PI**, freight costs consume **24.2% to 26.4%** of the product price (R$ 36.57–39.15) while customers face 15.5%–24.1% delay rates.

---

## 💡 Strategic Business Recommendations
1. **Early Warning & Proactive Intervention:** Trigger automated alerts and compensation vouchers before deliveries cross the **3-day late threshold** to prevent 1-star review collapses.
2. **Regional Fulfillment & Seller Onboarding:** Incentivize local seller onboarding in Northern/Northeastern states (AL, MA, SE, PI) and establish regional distribution hubs for top-selling categories (`beleza_saude`).
3. **Targeted Freight Subsidies:** Offer minimum-order free/subsidized shipping in high-freight states where shipping exceeds 24% of product value.
4. **Quality & Packaging Audit:** Investigate supplier quality and transit packaging for `moveis_escritorio` (3.75 rating) to reduce damage-related negative reviews.

---

## 🛠️ Tools & SQL Techniques Used
* **Database & Querying:** Google BigQuery (CTEs, `JOIN`s, `CASE WHEN`, `DATE_DIFF`, `COUNTIF`, `NULLIF`, `HAVING` sample thresholds)
* **Data Visualization:** Tableau Public
