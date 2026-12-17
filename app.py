import streamlit as st
import oracledb
import hashlib
import pandas as pd

# ---------- Database Connection ----------
DB_USER = "gad_admin"
DB_PASSWORD = "gad"
DB_DSN = "localhost:1521/ishimwe_29062_gad_motofuel_db"

def get_conn():
    return oracledb.connect(user=DB_USER, password=DB_PASSWORD, dsn=DB_DSN)

def hash_password(pw: str) -> str:
    return hashlib.sha256(pw.encode()).hexdigest()

# ---------- Auth ----------
def sign_up(username, password):
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "INSERT INTO app_users (username, password_hash) VALUES (:u, :p)",
                    u=username, p=hash_password(password)
                )
                conn.commit()
        return True, "Account created successfully!"
    except oracledb.IntegrityError:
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
                    return False, "Username not found."
                if row[0] == hash_password(password):
                    return True, "Login successful!"
                return False, "Wrong password."
    except Exception as e:
        return False, f"Error: {e}"

# ---------- Dashboard Data ----------
def get_drivers():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT driver_id, driver_name, driver_phone FROM drivers")
            return cur.fetchall()

def get_vehicles():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT plate_number, driver_id FROM vehicles")
            return cur.fetchall()

def get_trips():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT trip_id, plate_number, pickup_date, fare_amount FROM trips FETCH FIRST 50 ROWS ONLY")
            return cur.fetchall()

def get_fuel():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT fuel_id, plate_number, fuel_date, fuel_cost FROM fuel_purchases FETCH FIRST 50 ROWS ONLY")
            return cur.fetchall()

def get_counts():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT COUNT(*) FROM drivers")
            d = cur.fetchone()[0]
            cur.execute("SELECT COUNT(*) FROM vehicles")
            v = cur.fetchone()[0]
            cur.execute("SELECT COUNT(*) FROM trips")
            t = cur.fetchone()[0]
            cur.execute("SELECT COUNT(*) FROM fuel_purchases")
            f = cur.fetchone()[0]
            return d, v, t, f

def get_trip_trend():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT TRUNC(pickup_date) AS day, SUM(fare_amount) AS total
                FROM trips
                GROUP BY TRUNC(pickup_date)
                ORDER BY day
            """)
            rows = cur.fetchall()
            df = pd.DataFrame(rows, columns=["day", "total"])
            return df

# ---------- Page Config ----------
st.set_page_config(
    page_title="MotoFuel Tracker",
    page_icon="🛵",
    layout="wide",
    initial_sidebar_state="collapsed"
)

# ---------- Custom CSS ----------
st.markdown("""
    <style>
    .main-header {
        font-size: 2.5rem;
        font-weight: 700;
        color: #FF6B35;
        text-align: center;
        margin-bottom: 0.5rem;
    }
    .sub-header {
        font-size: 1.2rem;
        color: #888;
        text-align: center;
        margin-bottom: 2rem;
    }
    .stButton>button {
        width: 100%;
        background-color: #FF6B35;
        color: white;
        font-weight: 600;
        border-radius: 8px;
        padding: 0.6rem;
    }
    .stButton>button:hover {
        background-color: #E55A2B;
        color: white;
    }
    </style>
""", unsafe_allow_html=True)

# ---------- Session State ----------
if "logged_in" not in st.session_state:
    st.session_state.logged_in = False
if "username" not in st.session_state:
    st.session_state.username = ""

# ---------- AUTH PAGE ----------
if not st.session_state.logged_in:
    st.markdown('<div class="main-header">🛵 MotoFuel Tracker</div>', unsafe_allow_html=True)
    st.markdown('<div class="sub-header">Track your rides. Track your fuel. Track your profit.</div>', unsafe_allow_html=True)

    col1, col2, col3 = st.columns([1, 2, 1])

    with col2:
        tab1, tab2 = st.tabs(["🔐 Login", "📝 Sign Up"])

        with tab1:
            st.subheader("Welcome back")
            login_user = st.text_input("Username", key="login_user", placeholder="Enter your username")
            login_pass = st.text_input("Password", type="password", key="login_pass", placeholder="Enter your password")
            if st.button("Login", key="btn_login"):
                ok, msg = login(login_user, login_pass)
                if ok:
                    st.session_state.logged_in = True
                    st.session_state.username = login_user
                    st.success(msg)
                    st.rerun()
                else:
                    st.error(msg)

        with tab2:
            st.subheader("Create your account")
            new_user = st.text_input("New Username", key="new_user", placeholder="Choose a username")
            new_pass = st.text_input("New Password", type="password", key="new_pass", placeholder="Choose a password")
            new_pass2 = st.text_input("Confirm Password", type="password", key="new_pass2", placeholder="Confirm your password")
            if st.button("Sign Up", key="btn_signup"):
                if new_pass != new_pass2:
                    st.error("Passwords do not match.")
                else:
                    ok, msg = sign_up(new_user, new_pass)
                    if ok:
                        st.success(msg)
                    else:
                        st.error(msg)

# ---------- DASHBOARD PAGE ----------
else:
    # Sidebar
    with st.sidebar:
        st.markdown("### 🛵 MotoFuel Tracker")
        st.markdown(f"**User:** {st.session_state.username}")
        st.divider()
        st.markdown("**Navigation**")
        page = st.radio("Go to:", ["📊 Dashboard", "🚗 Drivers", "🛣️ Trips", "⛽ Fuel"], label_visibility="collapsed")
        st.divider()
        if st.button("🚪 Logout"):
            st.session_state.logged_in = False
            st.session_state.username = ""
            st.rerun()

    st.markdown(f"## 📊 Welcome, {st.session_state.username}!")

    # Metrics
    drivers_count, vehicles_count, trips_count, fuel_count = get_counts()

    col1, col2, col3, col4 = st.columns(4)
    col1.metric("🚗 Drivers", drivers_count)
    col2.metric("🛣️ Vehicles", vehicles_count)
    col3.metric("📅 Trips", trips_count)
    col4.metric("⛽ Fuel Purchases", fuel_count)

    st.divider()

    # Page content
    if page == "📊 Dashboard":
        st.subheader("📈 Trip Fare Trend")
        try:
            df = get_trip_trend()
            if not df.empty:
                st.line_chart(df.set_index("day"))
            else:
                st.info("No trip data yet.")
        except Exception as e:
            st.error(f"Could not load trend: {e}")

        st.subheader("📊 Overview")
        st.write("Use the sidebar to view Drivers, Trips, or Fuel records.")

    elif page == "🚗 Drivers":
        st.subheader("🚗 Drivers List")
        drivers = get_drivers()
        if drivers:
            df = pd.DataFrame(drivers, columns=["Driver ID", "Driver Name", "Phone"])
            st.dataframe(df, use_container_width=True, hide_index=True)
        else:
            st.info("No drivers found.")

    elif page == "🛣️ Trips":
        st.subheader("🛣️ Recent Trips")
        trips = get_trips()
        if trips:
            df = pd.DataFrame(trips, columns=["Trip ID", "Plate", "Pickup Date", "Fare (RWF)"])
            st.dataframe(df, use_container_width=True, hide_index=True)
        else:
            st.info("No trips found.")

    elif page == "⛽ Fuel":
        st.subheader("⛽ Fuel Purchases")
        fuel = get_fuel()
        if fuel:
            df = pd.DataFrame(fuel, columns=["Fuel ID", "Plate", "Fuel Date", "Cost (RWF)"])
            st.dataframe(df, use_container_width=True, hide_index=True)
        else:
            st.info("No fuel purchases found.")