import mysql.connector
import hashlib

conn = None
cursor = None
user_id = None
username = None

def get_int(prompt):
    try:
        return int(input(prompt))
    except ValueError:
        print("Please enter a valid number.")
        return None

def hash_password(pwd):
    return hashlib.sha256(pwd.encode()).hexdigest()

def connect():
    global conn, cursor
    try:
        conn = mysql.connector.connect(
            host="localhost",
            user="root",
            password="akshat",
            database="movie_db"
        )
        cursor = conn.cursor(dictionary=True)
        try:
            cursor.execute("""
                CREATE OR REPLACE VIEW vw_available_shows AS
                SELECT 
                    s.show_id, m.movie_id, m.title AS movie_title, m.language,
                    t.name AS theater_name, t.location, s.show_time, s.price, s.available_seats
                FROM Shows s
                JOIN Movies m ON s.movie_id = m.movie_id
                JOIN Theaters t ON s.theater_id = t.theater_id
                WHERE s.available_seats > 0
                ORDER BY s.show_time ASC
            """)
            conn.commit()
        except mysql.connector.Error as err:
            print(f"Update VW Error: {err}")
            
        return True
    except mysql.connector.Error as err:
        print(f"Error: {err}")
        return False

def register():
    uname = input("Username: ").strip()
    pwd = input("Password: ").strip()
    email = input("Email: ").strip()
    if not uname or not pwd or not email:
        print("All fields are required.")
        return
    try:
        cursor.execute("INSERT INTO Users (username, password_hash, email) VALUES (%s, %s, %s)", 
                        (uname, hash_password(pwd), email))
        conn.commit()
        print("Registration successful!")
    except mysql.connector.Error:
        print("Registration Failed: User/Email might already exist.")

def login():
    global user_id, username
    uname = input("Username: ").strip()
    pwd = input("Password: ").strip()
    cursor.execute("SELECT user_id, username FROM Users WHERE username=%s AND password_hash=%s", 
                    (uname, hash_password(pwd)))
    user = cursor.fetchone()
    if user:
        user_id = user['user_id']
        username = user['username']
        print(f"Welcome, {username}!")
    else:
        print("Invalid credentials.")

def display_top_movies():
    cursor.execute("SELECT * FROM vw_top_movies")
    rows = cursor.fetchall()
    print("\n--- Top Rated Movies ---")
    if not rows:
        print("No movies found.")
        return
    for row in rows:
        print(f"[{row['movie_id']}] {row['title']} | Rating: {row['average_rating']}")

def search_movies():
    term = input("Search title/genre: ").strip()
    if not term:
        print("Please enter a search term.")
        return
    query = f"%{term}%"
    cursor.execute("SELECT movie_id, title, genre FROM Movies WHERE title LIKE %s OR genre LIKE %s", (query, query))
    rows = cursor.fetchall()
    print("\n--- Search Results ---")
    if not rows:
        print("No movies found.")
        return
    for row in rows:
        print(f"[{row['movie_id']}] {row['title']} ({row['genre']})")

def book_ticket():
    cursor.execute("SELECT * FROM vw_available_shows")
    rows = cursor.fetchall()
    print("\n--- Available Shows ---")
    if not rows:
        print("No shows available.")
        return
    for row in rows:
        print(f"Show ID: {row['show_id']} | {row['movie_title']} at {row['theater_name']} ({row['location']}) | Time: {row['show_time']} | Rs.{row['price']} | Seats: {row['available_seats']}")
    
    if input("\nBook a ticket? (y/n): ").lower() != 'y':
        return
    show_id = get_int("Show ID: ")
    seats = get_int("Seats: ")
    if show_id is None or seats is None:
        return

    try:
        cursor.execute("CALL BookTicket(%s, %s, %s, @status)", (user_id, show_id, seats))
        conn.commit()
        cursor.execute("SELECT @status")
        status = cursor.fetchone()
        print(f"Booking Result: {list(status.values())[0]}")
    except mysql.connector.Error as e:
        print(f"Booking Error: {e}")

def rate_movie():
    movie_id = get_int("Movie ID: ")
    rating = get_int("Rating (1-5): ")
    if movie_id is None or rating is None:
        return
    if rating < 1 or rating > 5:
        print("Rating must be between 1 and 5.")
        return
    review = input("Review: ").strip()
    try:
        cursor.execute("INSERT INTO Ratings (user_id, movie_id, rating_score, review) VALUES (%s, %s, %s, %s)",
                        (user_id, movie_id, rating, review))
        conn.commit()
        print("Rating added! Movie averages automatically updated via Trigger.")
    except mysql.connector.Error:
        print("Failed (You may have already rated this movie).")

def show_recommendations():
    # First, check if user has booked anything
    cursor.execute("SELECT COUNT(*) AS c FROM Bookings WHERE user_id = %s", (user_id,))
    if cursor.fetchone()['c'] == 0:
        print("\n--- Recommended For You ---")
        print("No recommendations yet. Book a show first!")
        return

    query_genre = """
        SELECT m.movie_id, m.title, m.genre, m.average_rating 
        FROM Movies m 
        WHERE m.movie_id NOT IN (
            SELECT bm.movie_id FROM Bookings b JOIN Shows s ON b.show_id = s.show_id JOIN Movies bm ON s.movie_id = bm.movie_id WHERE b.user_id = %s
        ) 
        AND m.genre IN (
            SELECT bm.genre FROM Bookings b JOIN Shows s ON b.show_id = s.show_id JOIN Movies bm ON s.movie_id = bm.movie_id WHERE b.user_id = %s
        ) 
        ORDER BY m.average_rating DESC LIMIT 5
    """
    cursor.execute(query_genre, (user_id, user_id))
    results = cursor.fetchall()
    
    if results:
        print("\n--- Because you watched similar genres ---")
    else:
        # Fallback to top rated unseen movies
        query_top = """
            SELECT m.movie_id, m.title, m.genre, m.average_rating 
            FROM Movies m 
            WHERE m.movie_id NOT IN (
                SELECT bm.movie_id FROM Bookings b JOIN Shows s ON b.show_id = s.show_id JOIN Movies bm ON s.movie_id = bm.movie_id WHERE b.user_id = %s
            ) 
            ORDER BY m.average_rating DESC LIMIT 5
        """
        cursor.execute(query_top, (user_id,))
        results = cursor.fetchall()
        print("\n--- Top Rated Movies You Haven't Seen ---")

    if results:
        for row in results:
            print(f"-> {row['title']} [Rating: {row['average_rating']}, Genre: {row['genre']}]")
    else:
        print("You've seen everything! No new recommendations.")

def main():
    global user_id, username
    if not connect(): return
    
    try:
        while True:
            if user_id is None:
                print("\n--- MOVIE RECOMMENDATION SYSTEM ---")
                choice = input("1. Login\n2. Register\n3. Exit\nChoice: ")
                if choice == '1': login()
                elif choice == '2': register()
                elif choice == '3': break
            else:
                print(f"\n--- USER MENU: {username} ---")
                choice = input("1. Top Movies\n2. Search Movies\n3. Shows & Booking\n4. Recommendations\n5. Rate a Movie\n6. Logout\nChoice: ")
                if choice == '1': display_top_movies()
                elif choice == '2': search_movies()
                elif choice == '3': book_ticket()
                elif choice == '4': show_recommendations()
                elif choice == '5': rate_movie()
                elif choice == '6':
                    user_id = username = None
    except KeyboardInterrupt:
        pass
    finally:
        if conn: conn.close()
        print("\nExiting...")

if __name__ == "__main__":
    main()
