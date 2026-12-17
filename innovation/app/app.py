import streamlit as st
import oracledb
import hashlib
import pandas as pd
from datetime import date

# ==================== DATABASE ====================
DB_USER = "gad_admin"
DB_PASSWORD = "gad"
DB_DSN = "localhost:1521/ishimwe_29062_gad_motofuel_db"

def get_conn():
    return oracledb.connect(user=DB_USER, password=DB_PASSWORD, dsn=DB_DSN)

def hash_password(pw: str) -> str:
    return hashlib.sha256(pw.encode()).hexdigest()

# ==================== LOGGING ====================
def log_event(user, table, op, result):
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.callproc("log_auth_event", [user, table, op, result])
    except Exception:
        pass

# ==================== AUTH ====================
def sign_up(username, password):
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "INSERT INTO app_users (username, password_hash) VALUES (:u, :p)",
                    u=username, p=hash_password(password)
                )
                conn.commit()
        log_event(username, "APP_USERS", "SIGNUP", "ALLOWED")
        return True, "Account created successfully!"
    except oracledb.IntegrityError:
        log_event(username, "APP_USERS", "SIGNUP", "DENIED")
        return False, "Username already exists."
    except Exception as e:
        return False, f"Error: {e}"

def login(username, password):
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "SELECT password_hash FROM app_users WHERE username = :u",
                    u=username
                )
                row = cur.fetchone()
                if not row:
                    log_event(username, "APP_USERS", "LOGIN", "DENIED")
                    return False, "Username not found."
                if row[0] == hash_password(password):
                    log_event(username, "APP_USERS", "LOGIN", "ALLOWED")
                    return True, "Login successful!"
                log_event(username, "APP_USERS", "LOGIN", "DENIED")
                return False, "Wrong password."
    except Exception as e:
        return False, f"Error: {e}"

# ==================== DATA ====================
def get_drivers():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT driver_id, driver_name, driver_phone FROM drivers ORDER BY driver_id")
            return cur.fetchall()

def get_vehicles():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT plate_number, driver_id FROM vehicles ORDER BY plate_number")
            return cur.fetchall()

def get_trips():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT t.trip_id, t.plate_number, t.pickup_date, t.fare_amount, v.driver_id
                FROM trips t
                JOIN vehicles v ON t.plate_number = v.plate_number
                ORDER BY t.trip_id DESC
                FETCH FIRST 100 ROWS ONLY
            """)
            return cur.fetchall()

def get_fuel():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT fuel_id, plate_number, fuel_date, fuel_cost FROM fuel_purchases ORDER BY fuel_id DESC FETCH FIRST 100 ROWS ONLY")
            return cur.fetchall()

def get_audit():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT log_id, user_name, action_date, table_name, operation, result FROM audit_log ORDER BY log_id DESC FETCH FIRST 100 ROWS ONLY")
            return cur.fetchall()

def get_auth_log():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT log_id, user_name, action_date, operation, result FROM audit_log WHERE operation IN ('LOGIN','LOGOUT','SIGNUP') ORDER BY log_id DESC FETCH FIRST 100 ROWS ONLY")
            return cur.fetchall()

def get_counts():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT COUNT(*) FROM drivers"); d = cur.fetchone()[0]
            cur.execute("SELECT COUNT(*) FROM vehicles"); v = cur.fetchone()[0]
            cur.execute("SELECT COUNT(*) FROM trips"); t = cur.fetchone()[0]
            cur.execute("SELECT COUNT(*) FROM fuel_purchases"); f = cur.fetchone()[0]
            return d, v, t, f

# ==================== INSERT FUNCTIONS ====================
def insert_driver(name, phone):
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "INSERT INTO drivers (driver_name, driver_phone) VALUES (:n, :p)",
                    n=name, p=phone
                )
                conn.commit()
        log_event("app_user", "DRIVERS", "INSERT", "ALLOWED")
        return True, "✅ Driver added successfully!"
    except oracledb.DatabaseError as e:
        error, = e.args
        msg = str(error.message)
        if "ORA-20001" in msg:
            log_event("app_user", "DRIVERS", "INSERT", "DENIED")
            return False, "🚫 BLOCKED by trigger: weekday/holiday restriction!"
        return False, f"Error: {msg}"
    except Exception as e:
        return False, f"Error: {e}"

def insert_vehicle(plate, driver_id):
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "INSERT INTO vehicles (plate_number, driver_id) VALUES (:p, :d)",
                    p=plate, d=driver_id
                )
                conn.commit()
        log_event("app_user", "VEHICLES", "INSERT", "ALLOWED")
        return True, "✅ Vehicle added successfully!"
    except oracledb.DatabaseError as e:
        error, = e.args
        msg = str(error.message)
        if "ORA-20001" in msg:
            log_event("app_user", "VEHICLES", "INSERT", "DENIED")
            return False, "🚫 BLOCKED by trigger!"
        if "ORA-00001" in msg:
            return False, "❌ Plate already exists."
        if "ORA-02291" in msg:
            return False, "❌ Driver ID not found."
        return False, f"Error: {msg}"
    except Exception as e:
        return False, f"Error: {e}"

def insert_trip(plate, trip_date, fare):
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "INSERT INTO trips (plate_number, pickup_date, fare_amount) VALUES (:p, :d, :f)",
                    p=plate, d=trip_date, f=float(fare)
                )
                conn.commit()
        log_event("app_user", "TRIPS", "INSERT", "ALLOWED")
        return True, "✅ Trip added successfully!"
    except oracledb.DatabaseError as e:
        error, = e.args
        msg = str(error.message)
        if "ORA-20001" in msg:
            log_event("app_user", "TRIPS", "INSERT", "DENIED")
            return False, "🚫 BLOCKED by trigger!"
        if "ORA-02291" in msg:
            return False, "❌ Plate not found in VEHICLES."
        return False, f"Error: {msg}"
    except Exception as e:
        return False, f"Error: {e}"

def insert_fuel(plate, fuel_date, cost):
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "INSERT INTO fuel_purchases (plate_number, fuel_date, fuel_cost) VALUES (:p, :d, :c)",
                    p=plate, d=fuel_date, c=float(cost)
                )
                conn.commit()
        log_event("app_user", "FUEL_PURCHASES", "INSERT", "ALLOWED")
        return True, "✅ Fuel added successfully!"
    except oracledb.DatabaseError as e:
        error, = e.args
        msg = str(error.message)
        if "ORA-20001" in msg:
            log_event("app_user", "FUEL_PURCHASES", "INSERT", "DENIED")
            return False, "🚫 BLOCKED by trigger!"
        if "ORA-02291" in msg:
            return False, "❌ Plate not found in VEHICLES."
        return False, f"Error: {msg}"
    except Exception as e:
        return False, f"Error: {e}"

# ==================== PAGE CONFIG ====================
st.set_page_config(page_title="MotoFuel Tracker", page_icon="🛵", layout="wide", initial_sidebar_state="expanded")

if "logged_in" not in st.session_state: st.session_state.logged_in = False
if "username" not in st.session_state: st.session_state.username = ""
if "show_signup" not in st.session_state: st.session_state.show_signup = False

# ==================== CSS ====================
st.markdown("""
    <style>
    .main-header { font-size: 2.2rem; font-weight: 700; color: #FF6B35; text-align: center; }
    .login-card { background: white; padding: 2.5rem 2rem; border-radius: 16px;
        box-shadow: 0 10px 30px rgba(0,0,0,0.15); max-width: 450px; margin: 0 auto; }
    .login-title { text-align: center; font-size: 1.8rem; font-weight: 700; color: #1D4ED8; margin-bottom: 1.5rem; }
    .stButton > button { background-color: #1D4ED8; color: white; font-weight: 600; border-radius: 10px; }
    </style>
""", unsafe_allow_html=True)

# ==================== LOGIN / SIGNUP ====================
if not st.session_state.logged_in:
    st.markdown('<div class="main-header">🛵 MotoFuel Tracker</div>', unsafe_allow_html=True)
    st.markdown('<div style="text-align:center;color:#888;margin-bottom:2rem;">Track your rides. Track your fuel. Track your profit.</div>', unsafe_allow_html=True)

    col1, col2, col3 = st.columns([1, 1.2, 1])
    with col2:
        st.markdown('<div class="login-card">', unsafe_allow_html=True)
        if not st.session_state.show_signup:
            st.markdown('<div class="login-title">👤 Sign In</div>', unsafe_allow_html=True)
            login_user = st.text_input("", key="login_user", placeholder="Enter username", label_visibility="collapsed")
            login_pass = st.text_input("", type="password", key="login_pass", placeholder="Enter password", label_visibility="collapsed")
            if st.button("➜ Login", key="btn_login", use_container_width=True):
                ok, msg = login(login_user, login_pass)
                if ok:
                    st.session_state.logged_in = True
                    st.session_state.username = login_user
                    st.success(msg); st.rerun()
                else:
                    st.error(msg)
            if st.button("Don't have an account? Create one", key="btn_goto_signup", use_container_width=True):
                st.session_state.show_signup = True; st.rerun()
        else:
            st.markdown('<div class="login-title">📝 Create Account</div>', unsafe_allow_html=True)
            new_user = st.text_input("", key="new_user", placeholder="Choose a username", label_visibility="collapsed")
            new_pass = st.text_input("", type="password", key="new_pass", placeholder="Choose a password", label_visibility="collapsed")
            new_pass2 = st.text_input("", type="password", key="new_pass2", placeholder="Confirm password", label_visibility="collapsed")
            if st.button("Create Account", key="btn_signup", use_container_width=True):
                if not new_user or not new_pass:
                    st.warning("Please fill all fields.")
                elif new_pass != new_pass2:
                    st.error("Passwords do not match.")
                else:
                    ok, msg = sign_up(new_user, new_pass)
                    if ok:
                        st.success(msg)
                        st.session_state.show_signup = False
                        st.rerun()
                    else:
                        st.error(msg)
            if st.button("← Back to Login", key="btn_back_login", use_container_width=True):
                st.session_state.show_signup = False; st.rerun()
        st.markdown('</div>', unsafe_allow_html=True)

# ==================== DASHBOARD ====================
else:
    # Sidebar
    with st.sidebar:
        st.markdown("## 🛵 MotoFuel Tracker")
        st.markdown(f"👤 **{st.session_state.username}**")
        st.divider()
        page = st.radio(
            "Navigate",
            ["📊 Dashboard", "🚗 Drivers", "🛣️ Trips", "⛽ Fuel", "📜 Audit Log", "🔐 Auth Log"],
            label_visibility="collapsed"
        )
        st.divider()
        if st.button("🚪 Logout", use_container_width=True):
            log_event(st.session_state.username, "APP_USERS", "LOGOUT", "ALLOWED")
            st.session_state.logged_in = False
            st.session_state.username = ""
            st.rerun()

    # Header
    st.markdown(f"## 📊 Welcome, **{st.session_state.username}**!")

    if st.button("🔄 Refresh Data"):
        st.rerun()

    # Metrics
    d, v, t, f = get_counts()
    c1, c2, c3, c4 = st.columns(4)
    c1.metric("🚗 Drivers", d)
    c2.metric("🛣️ Vehicles", v)
    c3.metric("📅 Trips", t)
    c4.metric("⛽ Fuel", f)
    st.divider()

    # ============ DASHBOARD ============
    if page == "📊 Dashboard":
        st.subheader("📈 Trip Fare Trend")
        rows = get_trips()
        if rows:
            df = pd.DataFrame(rows, columns=["Trip ID", "Plate", "Date", "Fare", "Driver ID"])
            df["Date"] = pd.to_datetime(df["Date"])
            df = df.sort_values("Date")
            st.line_chart(df.set_index("Date")["Fare"])
        else:
            st.info("No trips yet.")

        st.subheader("📋 Recent Activity")
        log_rows = get_audit()
        if log_rows:
            st.dataframe(
                pd.DataFrame(log_rows[:10], columns=["Log ID", "User", "Date", "Table", "Operation", "Result"]),
                use_container_width=True, hide_index=True
            )

    # ============ DRIVERS ============
    elif page == "🚗 Drivers":
        st.subheader("🚗 Drivers List")
        rows = get_drivers()
        if rows:
            st.dataframe(pd.DataFrame(rows, columns=["ID", "Name", "Phone"]), use_container_width=True, hide_index=True)
        else:
            st.info("No drivers yet. Add one below.")

        st.divider()
        st.subheader("➕ Add New Driver")
        with st.form("form_driver", clear_on_submit=True):
            drv_name = st.text_input("Driver Name", placeholder="e.g. Alice")
            drv_phone = st.text_input("Phone", placeholder="e.g. 0788123456")
            submitted = st.form_submit_button("Add Driver", use_container_width=True)
            if submitted:
                if not drv_name or not drv_phone:
                    st.warning("Please fill both fields.")
                else:
                    ok, msg = insert_driver(drv_name, drv_phone)
                    if ok:
                        st.success(msg); st.rerun()
                    else:
                        st.error(msg)

        st.divider()
        st.subheader("🚗 Vehicles List")
        vehicles = get_vehicles()
        if vehicles:
            st.dataframe(pd.DataFrame(vehicles, columns=["Plate Number", "Driver ID"]), use_container_width=True, hide_index=True)
        else:
            st.info("No vehicles yet.")

        st.divider()
        st.subheader("➕ Add New Vehicle")
        drivers = get_drivers()
        if not drivers:
            st.warning("⚠️ Please add a driver first before adding a vehicle.")
        else:
            with st.form("form_vehicle", clear_on_submit=True):
                v_plate = st.text_input("Plate Number", placeholder="e.g. RAB 123 A")
                driver_options = {f"{r[1]} (ID: {r[0]})": r[0] for r in drivers}
                selected_label = st.selectbox("Select Driver", list(driver_options.keys()))
                v_driver = driver_options[selected_label]
                submitted = st.form_submit_button("Add Vehicle", use_container_width=True)
                if submitted:
                    if not v_plate:
                        st.warning("Please enter a plate number.")
                    else:
                        ok, msg = insert_vehicle(v_plate, v_driver)
                        if ok:
                            st.success(msg); st.rerun()
                        else:
                            st.error(msg)

    # ============ TRIPS ============
    elif page == "🛣️ Trips":
        st.subheader("🛣️ All Trips")
        rows = get_trips()
        if rows:
            st.dataframe(
                pd.DataFrame(rows, columns=["Trip ID", "Plate", "Date", "Fare", "Driver ID"]),
                use_container_width=True, hide_index=True
            )
        else:
            st.info("No trips yet.")

        st.divider()
        st.subheader("➕ Add New Trip")
        vehicles = get_vehicles()
        if not vehicles:
            st.warning("⚠️ Please add a vehicle first before adding a trip.")
        else:
            with st.form("form_trip", clear_on_submit=True):
                plate_options = [v[0] for v in vehicles]
                plate = st.selectbox("Select Plate", plate_options)
                trip_date = st.date_input("Pickup Date", value=date.today())
                fare = st.number_input("Fare (RWF)", min_value=0.0, step=100.0)
                submitted = st.form_submit_button("Add Trip", use_container_width=True)
                if submitted:
                    ok, msg = insert_trip(plate, trip_date, fare)
                    if ok:
                        st.success(msg); st.rerun()
                    else:
                        st.error(msg)

    # ============ FUEL ============
    elif page == "⛽ Fuel":
        st.subheader("⛽ Fuel Purchases")
        rows = get_fuel()
        if rows:
            st.dataframe(pd.DataFrame(rows, columns=["Fuel ID", "Plate", "Date", "Cost"]), use_container_width=True, hide_index=True)
        else:
            st.info("No fuel purchases yet.")

        st.divider()
        st.subheader("➕ Add New Fuel Purchase")
        vehicles = get_vehicles()
        if not vehicles:
            st.warning("⚠️ Please add a vehicle first before adding fuel.")
        else:
            with st.form("form_fuel", clear_on_submit=True):
                plate_options = [v[0] for v in vehicles]
                plate = st.selectbox("Select Plate", plate_options)
                fuel_date = st.date_input("Fuel Date", value=date.today())
                cost = st.number_input("Cost (RWF)", min_value=0.0, step=100.0)
                submitted = st.form_submit_button("Add Fuel", use_container_width=True)
                if submitted:
                    ok, msg = insert_fuel(plate, fuel_date, cost)
                    if ok:
                        st.success(msg); st.rerun()
                    else:
                        st.error(msg)

    # ============ AUDIT LOG ============
    elif page == "📜 Audit Log":
        st.subheader("📜 Full Audit Log (all attempts)")
        rows = get_audit()
        if rows:
            df = pd.DataFrame(rows, columns=["Log ID", "User", "Date", "Table", "Operation", "Result"])
            st.dataframe(df, use_container_width=True, hide_index=True)

            st.divider()
            st.subheader("📊 Summary")
            st.write(f"Total entries: **{len(df)}**")
            denied = df[df["Result"] == "DENIED"]
            allowed = df[df["Result"] == "ALLOWED"]
            st.write(f"✅ ALLOWED: **{len(allowed)}**")
            st.write(f"🚫 DENIED: **{len(denied)}**")
        else:
            st.info("No audit entries yet.")

    # ============ AUTH LOG ============
    elif page == "🔐 Auth Log":
        st.subheader("🔐 Login / Logout / Signup Log")
        rows = get_auth_log()
        if rows:
            st.dataframe(
                pd.DataFrame(rows, columns=["Log ID", "User", "Date", "Operation", "Result"]),
                use_container_width=True, hide_index=True
            )
        else:
            st.info("No auth entries yet.")