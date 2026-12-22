
import { useState, useEffect } from "react";
import { getRayfinClient } from "./lib/rayfin-client";

const emptySalesData: Record<string, number[]> = {
  "2016": Array(12).fill(0),
  "2017": Array(12).fill(0),
  "2018": Array(12).fill(0),
};

const months = [
  "Jan", "Feb", "Mar", "Apr", "May", "Jun",
  "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
];

const statusNames = [
  "Delivered",
  "Shipped",
  "Canceled",
  "Unavailable",
  "Invoiced",
  "Processing",
  "Created",
  "Approved",
];

type YearMetrics = {
  totalOrders: number;
  deliveredOrders: number;
  statuses: Record<string, number>;
};

const emptyYearMetrics = (): YearMetrics => ({
  totalOrders: 0,
  deliveredOrders: 0,
  statuses: {},
});

const money = (value: number) =>
  "R$ " + value.toLocaleString("en-US", {
    maximumFractionDigits: 0,
  });

const numberFormat = (value: number) =>
  value.toLocaleString("en-US");

function App() {
  const [year, setYear] = useState("All");
  const [month, setMonth] = useState("All");
  const [salesData, setSalesData] = useState(emptySalesData);
  const [yearMetrics, setYearMetrics] = useState<Record<string, YearMetrics>>({
    All: emptyYearMetrics(),
    "2016": emptyYearMetrics(),
    "2017": emptyYearMetrics(),
    "2018": emptyYearMetrics(),
  });
  const [loading, setLoading] = useState(true);
  const [dataError, setDataError] = useState("");

  useEffect(() => {
    let active = true;

    async function loadDashboardData() {
      try {
        const client = await getRayfinClient();

        // Sales by purchase date
        const salesResult =
          await client.connectors.powerbiassignment.executeQuery({
            query: `
              EVALUATE
              SUMMARIZECOLUMNS(
                'FACT_SALES'[PURCHASE_DATE_KEY],
                "TOTAL_SALES",
                  SUM('FACT_SALES'[PRODUCT_PRICE])
              )
              ORDER BY 'FACT_SALES'[PURCHASE_DATE_KEY]
            `,
          });

        if (salesResult.status !== "success") {
          throw new Error("Sales query failed");
        }

        const newSalesData: Record<string, number[]> = {
          "2016": Array(12).fill(0),
          "2017": Array(12).fill(0),
          "2018": Array(12).fill(0),
        };

        for (const row of salesResult.table.rows) {
          const dateKey = Number(row[0]);
          const sales = Number(row[1]);

          if (!Number.isFinite(dateKey) || !Number.isFinite(sales)) continue;

          const dateText = String(dateKey);
          const rowYear = dateText.slice(0, 4);
          const month = Number(dateText.slice(4, 6));

          if (newSalesData[rowYear] && month >= 1 && month <= 12) {
            newSalesData[rowYear][month - 1] += sales;
          }
        }

        // Order counts by purchase date and status
        const ordersResult =
          await client.connectors.powerbiassignment.executeQuery({
            query: `
              EVALUATE
              SUMMARIZECOLUMNS(
                'FACT_ORDERS'[PURCHASE_DATE_KEY],
                'FACT_ORDERS'[ORDER_STATUS],
                "ORDER_COUNT",
                  DISTINCTCOUNT('FACT_ORDERS'[ORDER_ID])
              )
              ORDER BY
                'FACT_ORDERS'[PURCHASE_DATE_KEY],
                'FACT_ORDERS'[ORDER_STATUS]
            `,
          });

        if (ordersResult.status !== "success") {
          throw new Error("Order status query failed");
        }

        const newMetrics: Record<string, YearMetrics> = {
          All: emptyYearMetrics(),
          "2016": emptyYearMetrics(),
          "2017": emptyYearMetrics(),
          "2018": emptyYearMetrics(),
        };

        // Create monthly buckets for each year and cross-year month totals.
        for (const y of ["2016", "2017", "2018"]) {
          for (let m = 1; m <= 12; m++) {
            const mm = String(m).padStart(2, "0");
            newMetrics[`${y}-${mm}`] = emptyYearMetrics();
            if (!newMetrics[`Month-${mm}`]) {
              newMetrics[`Month-${mm}`] = emptyYearMetrics();
            }
          }
        }

        for (const row of ordersResult.table.rows) {
          const dateKey = Number(row[0]);
          const status = String(row[1]).toLowerCase();
          const orderCount = Number(row[2]);

          if (!Number.isFinite(dateKey) || !Number.isFinite(orderCount)) continue;

          const dateText = String(dateKey);
          const rowYear = dateText.slice(0, 4);
          const rowMonth = dateText.slice(4, 6);
          if (!newMetrics[rowYear] || !/^\d{2}$/.test(rowMonth)) continue;

          const targetKeys = [
            rowYear,
            "All",
            `${rowYear}-${rowMonth}`,
            `Month-${rowMonth}`,
          ];

          for (const key of targetKeys) {
            const target = newMetrics[key];
            target.totalOrders += orderCount;
            target.statuses[status] = (target.statuses[status] || 0) + orderCount;
            if (status === "delivered") {
              target.deliveredOrders += orderCount;
            }
          }
        }

        if (active) {
          setSalesData(newSalesData);
          setYearMetrics(newMetrics);
          setDataError("");
          console.log("DASHBOARD DATA:", { newSalesData, newMetrics });
        }
      } catch (error) {
        console.error("Failed to load dashboard data:", error);
        if (active) {
          setDataError(
            error instanceof Error ? error.message : "Unknown error"
          );
        }
      } finally {
        if (active) setLoading(false);
      }
    }

    void loadDashboardData();

    return () => {
      active = false;
    };
  }, []);

  const selectedMonthIndex = month === "All" ? -1 : Number(month) - 1;

  const monthlySales = months.map((monthName, i) => {
    const monthValue =
      year === "All"
        ? salesData["2016"][i] + salesData["2017"][i] + salesData["2018"][i]
        : salesData[year][i];

    return {
      month: monthName,
      value: selectedMonthIndex === -1 || selectedMonthIndex === i ? monthValue : 0,
    };
  });

  const totalSales = monthlySales.reduce(
    (sum, item) => sum + item.value,
    0
  );

  const maxSales = Math.max(
    ...monthlySales.map((item) => item.value),
    1
  );

  const metricKey =
    month === "All"
      ? year
      : year === "All"
        ? `Month-${month}`
        : `${year}-${month}`;

  const selectedMetrics = yearMetrics[metricKey] || emptyYearMetrics();
  const totalOrders = selectedMetrics.totalOrders;
  const aov = totalOrders > 0 ? totalSales / totalOrders : 0;
  const deliveryRate =
    totalOrders > 0
      ? (selectedMetrics.deliveredOrders / totalOrders) * 100
      : 0;

  const monthLabel =
    month === "All" ? "All Months" : months[Number(month) - 1];
  const filterDescription =
    year === "All" ? "All available years" : `Year ${year}`;
  const selectedPeriodLabel =
    year === "All"
      ? month === "All" ? "All Years" : `${monthLabel} · All Years`
      : month === "All" ? year : `${monthLabel} ${year}`;

  const orderStatuses = statusNames.map((name) => ({
    name,
    value: selectedMetrics.statuses[name.toLowerCase()] || 0,
  }));

  const maxStatus = Math.max(
    ...orderStatuses.map((item) => item.value),
    1
  );

  return (
    <main className="dashboard">
      <style>{`
        * { box-sizing: border-box; }
        body {
          margin: 0;
          background: #f3f6fb;
          font-family: Inter, Arial, sans-serif;
        }
        .dashboard {
          min-height: 100vh;
          padding: 30px;
          color: #172b4d;
          max-width: 1600px;
          margin: auto;
        }
        .header {
          display: flex;
          justify-content: space-between;
          align-items: center;
          flex-wrap: wrap;
          gap: 16px;
          margin-bottom: 28px;
        }
        .brand {
          display: flex;
          align-items: center;
          gap: 12px;
        }
        .logo {
          width: 46px;
          height: 46px;
          background: #01514F;
          color: white;
          border-radius: 12px;
          display: grid;
          place-items: center;
          font-size: 23px;
          font-weight: 800;
        }
        .header h1 {
          font-size: 26px;
          margin: 0;
          color: #102b46;
        }
        .subtitle {
          color: #718096;
          font-size: 13px;
          margin-top: 5px;
        }
        .filter {
          background: white;
          border: 1px solid #dce4ee;
          padding: 10px 14px;
          border-radius: 9px;
          color: #263c55;
          font-size: 14px;
        }
        .section-title {
          font-size: 16px;
          font-weight: 700;
          margin: 0 0 16px;
          color: #243b53;
        }
        .kpis {
          display: grid;
          grid-template-columns: repeat(4, minmax(0,1fr));
          gap: 16px;
          margin-bottom: 22px;
        }
        .card {
          background: white;
          border: 1px solid #e5eaf1;
          border-radius: 13px;
          padding: 20px;
          box-shadow: 0 3px 12px rgba(25,50,80,.035);
        }
        .kpi-label {
          color: #718096;
          font-size: 13px;
          margin-bottom: 12px;
        }
        .kpi-value {
          font-size: 27px;
          font-weight: 750;
          color: #102b46;
          letter-spacing: -.5px;
        }
        .kpi-note {
          color: #8795a6;
          font-size: 11px;
          margin-top: 8px;
        }
        .content-grid {
          display: grid;
          grid-template-columns: 1.65fr 1fr;
          gap: 18px;
          margin-bottom: 18px;
        }
        .chart {
          display: flex;
          align-items: end;
          gap: 10px;
          height: 230px;
          padding: 15px 5px 0;
          border-bottom: 1px solid #e8edf3;
        }
        .bar-column {
          flex: 1;
          height: 100%;
          display: flex;
          flex-direction: column;
          justify-content: end;
          align-items: center;
          gap: 8px;
          min-width: 0;
        }
        .bar {
          width: 100%;
          max-width: 36px;
          min-height: 2px;
          background: #01514F;
          border-radius: 5px 5px 0 0;
          transition: height .25s;
        }
        .bar-label {
          color: #718096;
          font-size: 11px;
        }
        .legend {
          color: #718096;
          font-size: 12px;
          margin-top: 13px;
        }
        .status-row {
          display: grid;
          grid-template-columns: 95px 1fr 55px;
          align-items: center;
          gap: 10px;
          margin: 14px 0;
          font-size: 12px;
        }
        .track {
          height: 9px;
          background: #edf1f6;
          border-radius: 10px;
          overflow: hidden;
        }
        .progress {
          height: 100%;
          background: #01514F;
          border-radius: 10px;
        }
        .status-number {
          text-align: right;
          color: #526579;
        }
        .bottom-grid {
          display: grid;
          grid-template-columns: 1fr 1fr;
          gap: 18px;
        }
        .info {
          color: #718096;
          font-size: 12px;
          line-height: 1.7;
        }
        .footer {
          text-align: center;
          color: #8a98a9;
          font-size: 11px;
          padding: 24px 0 5px;
        }
        @media(max-width: 850px) {
          .dashboard { padding: 18px; }
          .kpis { grid-template-columns: repeat(2,minmax(0,1fr)); }
          .content-grid,.bottom-grid { grid-template-columns: 1fr; }
        }
        @media(max-width: 480px) {
          .kpi-value { font-size: 21px; }
          .chart { gap: 5px; }
          .bar-label { font-size: 9px; }
        }
      `}</style>

      <header className="header">
        <div className="brand">
          <div className="logo">R</div>
          <div>
            <h1>Retail Analytics</h1>
            <div className="subtitle">
              OLIST E-COMMERCE · BUSINESS INTELLIGENCE
            </div>
          </div>
        </div>

        <div style={{ display: "flex", alignItems: "center", gap: 16, flexWrap: "wrap" }}>
          <label>
            <span style={{ fontSize: 12, color: "#718096", marginRight: 9 }}>
              Year
            </span>
            <select
              className="filter"
              value={year}
              onChange={(e) => setYear(e.target.value)}
            >
              <option value="All">All Years</option>
              <option value="2016">2016</option>
              <option value="2017">2017</option>
              <option value="2018">2018</option>
            </select>
          </label>

          <label>
            <span style={{ fontSize: 12, color: "#718096", marginRight: 9 }}>
              Month
            </span>
            <select
              className="filter"
              value={month}
              onChange={(e) => setMonth(e.target.value)}
            >
              <option value="All">All Months</option>
              {months.map((monthName, index) => (
                <option key={monthName} value={String(index + 1).padStart(2, "0")}>
                  {monthName}
                </option>
              ))}
            </select>
          </label>
        </div>
      </header>

      <h2 className="section-title">Business Overview</h2>

      <section className="kpis">
        <div className="card">
          <div className="kpi-label">Total Sales</div>
          <div className="kpi-value">
            {loading ? "Loading..." : money(totalSales)}
          </div>
          <div className="kpi-note">
            {month === "All" ? filterDescription : `${monthLabel} · ${year === "All" ? "All years" : year}`}
          </div>
        </div>

        <div className="card">
          <div className="kpi-label">Total Orders</div>
          <div className="kpi-value">
            {loading ? "Loading..." : numberFormat(totalOrders)}
          </div>
          <div className="kpi-note">Unique orders</div>
        </div>

        <div className="card">
          <div className="kpi-label">Average Order Value</div>
          <div className="kpi-value">
            {loading ? "Loading..." : money(aov)}
          </div>
          <div className="kpi-note">Sales per order</div>
        </div>

        <div className="card">
          <div className="kpi-label">Delivery Rate</div>
          <div className="kpi-value">
            {loading ? "Loading..." : `${deliveryRate.toFixed(2)}%`}
          </div>
          <div className="kpi-note">Delivered orders / Total orders</div>
        </div>
      </section>

      <section className="content-grid">
        <div className="card">
          <h2 className="section-title">Monthly Sales Trend</h2>
          {dataError && (
            <div role="alert" style={{ color: "#c0392b", fontSize: 12 }}>
              Unable to load dashboard data: {dataError}
            </div>
          )}
          <div className="chart">
            {monthlySales.map((item) => (
              <div
                className="bar-column"
                key={item.month}
                title={`${item.month}: ${money(item.value)}`}
              >
                <div
                  className="bar"
                  style={{
                    height: `${(item.value / maxSales) * 175}px`
                  }}
                />
                <span className="bar-label">{item.month}</span>
              </div>
            ))}
          </div>

          <div className="legend">
            {selectedPeriodLabel} · Total sales: <strong>{money(totalSales)}</strong>
          </div>
        </div>

        <div className="card">
          <h2 className="section-title">
            Order Status Distribution ({selectedPeriodLabel})
          </h2>

          {orderStatuses.map((item) => (
            <div className="status-row" key={item.name}>
              <span>{item.name}</span>
              <div className="track">
                <div
                  className="progress"
                  style={{
                    width: `${totalOrders > 0 ? (item.value / totalOrders) * 100 : 0}%`
                  }}
                />
              </div>
              <span className="status-number">
                {numberFormat(item.value)}
              </span>
            </div>
          ))}

          <div className="legend">
            Total orders: <strong>{numberFormat(totalOrders)}</strong>
          </div>
        </div>
      </section>

      <section className="bottom-grid">
        <div className="card">
          <h2 className="section-title">Data Model</h2>
          <div className="info">
            <strong>Sales Analytics</strong><br />
            FACT_SALES · FACT_ORDERS · FACT_PAYMENTS<br />
            DIM_CUSTOMER · DIM_PRODUCT · DIM_SELLER · DIM_DATE
          </div>
        </div>

        <div className="card">
          <h2 className="section-title">Data Source</h2>
          <div className="info">
            Olist Brazilian E-Commerce Dataset<br />
            Source: Snowflake Data Warehouse<br />
            Architecture: RAW → STAGING → MART
          </div>
        </div>
      </section>

      <footer className="footer">
        RETAIL ANALYTICS · DATA ENGINEERING & BUSINESS INTELLIGENCE
      </footer>
    </main>
  );
}

export default App;
