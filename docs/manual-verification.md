# Manual verification checklist

The automated tests build and click every screen, but they do not replace someone using the program.
This list covers what a person should try once before submitting. Tick each box and note anything odd.

## Preparation

1. Build: `mvn clean package`.
2. Start from an empty database so the demo data is fresh:
   `java -Dchinookair.db=/tmp/chinookair-check.db -jar target/ChinookAir.jar`
   (delete `/tmp/chinookair-check.db` first if it exists). The confirmation files are written to
   `~/.chinookair/confirmations/`.
3. Accounts: `customer1` / `customer123`, `agent1` / `agent123`, `admin` / `admin123`.
4. A valid card for the payment screen: `4111 1111 1111 1111`, expiry `12/30`, any name.
5. Demo flights run for 60 days from the first start, for example AC101 from YYC to YVR every day at 07:00.

## Everyone

- [ ] First start: the monthly promotion dialog appears once. Close it. Quit and start again with the same
      database: it does not appear again.
- [ ] Start with `-Dchinookair.today=2027-02-01` on the same database: the promotion appears once more, because it
      is a new month (there are no flights that far ahead, so a search finds none).
- [ ] Login with an empty username or password: the field is named in the message.
- [ ] Login with a wrong password or an unknown user: `Invalid username or password` in both cases.
- [ ] Register a new customer: password shorter than 8 characters, a password without a digit, an email that is not
      `name@domain`, a username already taken and an email already registered are each refused with a plain message.
      A valid registration returns to the login with the new account usable.
- [ ] Each role sees only its own tabs: customer (Find flights, My reservations, My profile), agent (Customers,
      Payment records, Schedule), administrator (Flights, Routes, Aircraft, Schedule). Log out returns to the login.
- [ ] Resize the window to its smallest size: nothing is cut off and the page scrolls instead.

## Customer

**Search and book**
- [ ] Search YYC to YVR for tomorrow: flights show times, price and seats left. Origin equal to destination, or a date in
      the past, is refused with a message.
- [ ] A search that finds nothing (a route or day with no flight) says so and can be changed.
- [ ] Choose a flight, then a business seat (rows 1 and 2): the price is 1.5 times the economy price.
- [ ] Economy seat: the summary shows the flight, seat and price. Back returns to the search.

**Pay**
- [ ] Empty name, a card number that is not 16 digits, a bad expiry (`1/30`) and an expired card each show a message
      next to the field.
- [ ] A card number with spaces or hyphens is accepted.
- [ ] A card ending in `0000` is declined with `Card declined`; the reservation stays waiting. Pay again with the valid
      card: approved.
- [ ] A debit payment above 5000.00 is declined with `Amount is over the debit limit of 5000.00`. To try it, add a
      flight as administrator with base price 4000.00 and book a business seat (6000.00) as a customer.
- [ ] After approval the confirmation shows number, flight, seat and amount. The file
      `~/.chinookair/confirmations/<number>.txt` exists and contains no full card number.
- [ ] Cancel booking on the payment screen: the reservation is cancelled and the seat is free again.

**My reservations and profile**
- [ ] The new reservation is under Upcoming with its status. Cancel it: the question mentions the refund, and the
      reservation moves to Cancelled.
- [ ] A reservation left unpaid shows Pay now and Cancel reservation.
- [ ] Profile: change the phone number and save; leave the name empty and save: refused. Open the tab again: the change
      is kept.

## Flight agent

- [ ] Customers: search by part of a name or email. Select a customer: Book a flight, Reservations and Modify a
      reservation are enabled; with nobody selected they are disabled.
- [ ] New customer: create one with a starting password; a duplicate username is refused.
- [ ] Book a flight for the selected customer: the booking is for that customer (check under their Reservations), and
      Book another flight on the confirmation keeps the same customer.
- [ ] Modify a confirmed reservation to another seat of the same price: it stays confirmed and the confirmation file
      shows the new seat.
- [ ] Modify to a dearer flight: the old payment is refunded, the reservation waits for payment, and paying again
      confirms it.
- [ ] A cancelled reservation, or one on a flight that has left, cannot be modified.
- [ ] Payment records of a customer show approved, declined and refunded payments with only the last four card digits.
- [ ] Schedule: show a date range; a last day before the first day is refused.
- [ ] An agent cannot reach the flight, route or aircraft screens.

## Administrator

- [ ] Flights: add a flight (new number, future departure, arrival after departure, route, airline, aircraft, price).
      It appears in the customer search with all its seats.
- [ ] Refused with a message: an existing flight number, a departure in the past, an arrival before the departure, and
      an aircraft that is already on another flight at that time. A bad date shows how it must look.
- [ ] Update a flight's times and price; remove a flight with no reservations; remove a flight that has an active
      reservation (`Cannot remove a flight with active reservations`).
- [ ] Routes: add a route; a route that already exists is refused; a route used by a flight cannot be removed, an unused
      one can.
- [ ] Aircraft: add one; rows 0 or 61 and seats per row 0 or 7 are refused; one used by a flight cannot be removed.
- [ ] Schedule: change a flight's times; a clash with another flight of the same aircraft is refused.
- [ ] An administrator cannot book flights or see customers.

## Persistence

Quit with the window's close button (not by killing the process), then start the program again with the same
database.

- [ ] The accounts, flights, reservations, payments and the new customer from the checks above are still there.
- [ ] A cancelled reservation is still cancelled and its seat is still free.
- [ ] Optional, with the `sqlite3` command line tool:
      `sqlite3 /tmp/chinookair-check.db "select confirmation_number, status, seat_no from reservation;"`
      `sqlite3 /tmp/chinookair-check.db "select masked_card, status from payment;"` (only `**** **** **** 1234` forms)
      `sqlite3 /tmp/chinookair-check.db "select username, substr(password_hash,1,10) from app_user;"` (starts with
      `pbkdf2$`, never a readable password)
- [ ] Optional: start a second copy with the same database file and try to book the seat the first copy is holding: the
      second copy says the seat was just taken.

## Result

Record who ran the checks, on which operating system and Java version, and any problem found.
