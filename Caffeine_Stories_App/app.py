from flask import Flask, render_template, request, redirect
from db import get_connection

app = Flask(__name__)

@app.route("/", methods=["GET"])
def dashboard():
    table = request.args.get("table", "menu_items")
    analysis = request.args.get("analysis")

    conn = get_connection()
    cur = conn.cursor(dictionary=True)

    # ---------- TABLE LIST ----------
    cur.execute("SHOW TABLES")
    tables = [list(t.values())[0] for t in cur.fetchall()]

    # ---------- TABLE DATA ----------
    cur.execute(f"SELECT * FROM {table}")
    rows = cur.fetchall()
    columns = list(rows[0].keys()) if rows else []
    pk_col = columns[0] if columns else None

    # ---------- ANALYTICS ----------
    queries = {
        "total_revenue": """
            SELECT SUM(amount) AS total_revenue
            FROM payments WHERE payment_status='SUCCESS'
        """,
        "daily_sales": """
            SELECT DATE(o.order_datetime) AS order_date,
                   COUNT(DISTINCT o.order_id) AS total_orders,
                   SUM(p.amount) AS daily_revenue
            FROM orders o
            JOIN payments p ON o.order_id = p.order_id
            WHERE p.payment_status='SUCCESS'
            GROUP BY DATE(o.order_datetime)
        """,
        "monthly_revenue": """
            SELECT DATE_FORMAT(o.order_datetime,'%Y-%m') AS month,
                   SUM(p.amount) AS monthly_revenue
            FROM orders o
            JOIN payments p ON o.order_id = p.order_id
            WHERE p.payment_status='SUCCESS'
            GROUP BY month
        """,
        "top_items": """
            SELECT mi.item_name, SUM(oi.quantity) AS total_quantity_sold
            FROM order_items oi
            JOIN menu_items mi ON oi.item_id = mi.item_id
            GROUP BY mi.item_name
            ORDER BY total_quantity_sold DESC
            LIMIT 5
        """,
        "category_revenue": """
            SELECT c.category_name, SUM(oi.quantity * mi.price) AS revenue
            FROM order_items oi
            JOIN menu_items mi ON oi.item_id = mi.item_id
            JOIN categories c ON mi.category_id = c.category_id
            GROUP BY c.category_name
        """,
        "customer_ltv": """
            SELECT c.customer_name, SUM(p.amount) AS lifetime_value
            FROM customers c
            JOIN orders o ON c.customer_id = o.customer_id
            JOIN payments p ON o.order_id = p.order_id
            WHERE p.payment_status='SUCCESS'
            GROUP BY c.customer_name
        """,
        "employee_sales": """
            SELECT e.employee_name,
                   COUNT(DISTINCT o.order_id) AS total_orders_handled,
                   SUM(p.amount) AS total_sales
            FROM employees e
            JOIN orders o ON e.employee_id = o.employee_id
            JOIN payments p ON o.order_id = p.order_id
            WHERE p.payment_status='SUCCESS'
            GROUP BY e.employee_name
        """,
        "profit_analysis": """
            SELECT mi.item_name,
                   SUM((mi.price - si.cost_price) * oi.quantity) AS total_profit
            FROM order_items oi
            JOIN menu_items mi ON oi.item_id = mi.item_id
            JOIN supplier_items si ON mi.item_id = si.item_id
            GROUP BY mi.item_name
        """,
        "inventory_alert": """
            SELECT mi.item_name, i.stock_quantity, i.reorder_level
            FROM inventory i
            JOIN menu_items mi ON i.item_id = mi.item_id
            WHERE i.stock_quantity <= i.reorder_level
        """,
        "payment_method": """
            SELECT payment_method,
                   COUNT(*) AS total_transactions,
                   SUM(amount) AS total_amount
            FROM payments
            WHERE payment_status='SUCCESS'
            GROUP BY payment_method
        """
    }

    analytics_result = []
    analytics_columns = []

    if analysis in queries:
        cur.execute(queries[analysis])
        analytics_result = cur.fetchall()
        if analytics_result:
            analytics_columns = analytics_result[0].keys()

    conn.close()

    return render_template(
        "dashboard.html",
        tables=tables,
        table=table,
        rows=rows,
        columns=columns,
        pk_col=pk_col,
        analytics_result=analytics_result,
        analytics_columns=analytics_columns,
        analysis=analysis
    )


# ---------- ADD ----------
@app.route("/add/<table>", methods=["GET", "POST"])
def add_record(table):
    conn = get_connection()
    cur = conn.cursor(dictionary=True)

    cur.execute(f"DESCRIBE {table}")
    columns = [c["Field"] for c in cur.fetchall()]

    if request.method == "POST":
        values = [request.form[col] for col in columns]
        placeholders = ",".join(["%s"] * len(values))
        cur.execute(f"INSERT INTO {table} VALUES ({placeholders})", values)
        conn.commit()
        conn.close()
        return redirect(f"/?table={table}")

    conn.close()
    return render_template("form.html", table=table, columns=columns)


# ---------- EDIT ----------
@app.route("/edit/<table>/<pk>", methods=["GET", "POST"])
def edit_record(table, pk):
    conn = get_connection()
    cur = conn.cursor(dictionary=True)

    cur.execute(f"DESCRIBE {table}")
    columns = [c["Field"] for c in cur.fetchall()]
    pk_col = columns[0]

    cur.execute(f"SELECT * FROM {table} WHERE {pk_col}=%s", (pk,))
    row = cur.fetchone()

    if request.method == "POST":
        values = [request.form[col] for col in columns[1:]]
        sql = f"""
            UPDATE {table}
            SET {', '.join([f'{c}=%s' for c in columns[1:]])}
            WHERE {pk_col}=%s
        """
        cur.execute(sql, values + [pk])
        conn.commit()
        conn.close()
        return redirect(f"/?table={table}")

    conn.close()
    return render_template("form.html", table=table, columns=columns, row=row)


# ---------- DELETE ----------
@app.route("/delete/<table>/<pk>")
def delete_record(table, pk):
    conn = get_connection()
    cur = conn.cursor()

    cur.execute(f"DESCRIBE {table}")
    pk_col = cur.fetchone()[0]

    cur.execute(f"DELETE FROM {table} WHERE {pk_col}=%s", (pk,))
    conn.commit()
    conn.close()

    return redirect(f"/?table={table}")


if __name__ == "__main__":
    app.run(debug=True)
