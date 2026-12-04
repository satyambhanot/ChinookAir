# ChinookAir

A flight reservation system for the ENSF 614 term project (University of Calgary, Group 15).
It is a standalone desktop program written in Java (Swing for the screens, SQLite for the data). One person uses it at a
time and logs in as a customer, a flight agent or an administrator; each role gets its own screens.
Payment is simulated, nothing is sent over a network, and no internet connection is needed to run it.

## What it does

- **Customers** search for flights by origin, destination, date and airline, choose an economy or business seat, pay,
  receive a confirmation, and cancel or review their reservations and edit their profile.
- **Flight agents** look after customers: create and edit customer profiles, book flights and modify or cancel
  reservations for them, check payment records and view the flight schedule.
- **Administrators** add, update and remove flights, routes and aircraft, and change departure times.
- **Monthly promotion:** the first time the program starts in a calendar month it shows one randomly chosen
  promotion, once.

Business class (rows 1 and 2 of every aircraft) costs 1.5 times the economy fare. A card ending in `0000` is
declined, and a debit payment over 5000.00 is declined; every other valid card is approved. Only the last four
digits of a card are stored.

## Demo accounts

The first start creates these accounts. They are demonstration credentials for this course project.

| Role | Username | Password |
|---|---|---|
| Customer | `customer1` | `customer123` |
| Flight agent | `agent1` | `agent123` |
| Administrator | `admin` | `admin123` |

A test card for the payment screen: number `4111 1111 1111 1111`, expiry `12/30`, any name.

## Run the program

You need Java 17 or newer (check with `java -version`). Maven is not needed to run the jar.
Open a terminal in the folder that holds `ChinookAir.jar` and run:

```
java -jar ChinookAir.jar
```

A small logo window appears, and after a few seconds on the very first start (the demo flights are being made) the
promotion and the login screen follow. To check that the jar works without opening a window:

```
java -jar ChinookAir.jar --selftest
```

It prints `SELFTEST OK` and exits with code 0. It uses a throw-away in-memory database and does not touch your data.
The program needs a graphical desktop; on a machine without one only `--selftest` works.
It was run by hand on macOS; the automated build and tests also run on Linux (Ubuntu, Java 17). It has not been tried on
Windows, though nothing in it is specific to one operating system.

## Build, test and run from source

You need JDK 17 or newer and Maven 3 (3.9.14 was used), and an internet connection the first time so Maven can download the
dependencies. From the folder with `pom.xml`:

```
mvn clean verify
java -jar target/ChinookAir.jar
```

`mvn clean verify` checks the code style (Checkstyle, 120 columns), compiles, runs the unit tests and builds
`target/ChinookAir.jar`, which contains everything it needs (SQLite driver, look-and-feel and font).
Use `mvn clean package -DskipTests` to build the jar without running the tests. The test report is in
`target/surefire-reports/` and the coverage report in `target/site/jacoco/index.html`.
There are 1,135 tests. Without a display the 25 that open windows skip themselves and the rest still run.

## Data and persistence

- The first start creates the database `.chinookair/chinookair.db` inside your home folder (on Windows
  `C:\Users\<you>\.chinookair\chinookair.db`) and fills it with 6 airports, 3 airlines, 3 aircraft,
  flights for the next 60 days, 12 promotions and the three accounts above. Later starts use that file, so accounts,
  reservations and payments are kept between runs. Demo flights are only created once, so after 60 days start with a
  new database to get new ones.
- Confirmation files (`<number>.txt`) are written to `.chinookair/confirmations/` in the same home folder.
- To keep your own data apart, point the program at another database file. Every `-D` option goes before `-jar`:

  ```
  java -Dchinookair.db=demo.db -jar ChinookAir.jar
  ```

  A file that does not exist is created and filled; delete it to start over.
- `-Dchinookair.today=2027-02-01` makes the program treat that day as today, for trying the promotion in another month.
  Combine it with a new database file, because the demo flights are made relative to that date.
- The promotion appears when the month stored in the database is not the current month, so the first start in a month
  shows it and later starts in that month do not.

## Architecture

Three layers, one Java package each, under `src/main/java/ca/ucalgary/chinookair/`:

```
presentation/       Swing screens (boundary classes)
business/control/   controllers, one per use case: search, booking, payment, ...
business/entity/    domain classes: Flight, Reservation, Payment, the users, ...
data/               SQLite connection, DAO interfaces and implementations, schema, demo data
util/               password hashing (PBKDF2)
```

`ChinookAir` is the entry point, `AppContext` is the only class that creates the controllers and the DAOs, and
`SelfTest` is the check behind `--selftest`. Screens call controllers, controllers use entities and DAO interfaces,
and nothing in `presentation` touches the database; `ArchitectureTest` fails the build if that rule is broken.
Seven design patterns are used: DAO, Singleton, Strategy, State, Factory, Observer and Unit of Work (the last keeps a
payment and its reservation, or a flight and its seats, in one database transaction).

Technology: Java 17, Swing with FlatLaf and the Inter font, SQLite through `sqlite-jdbc`, Maven, JUnit 5, ArchUnit,
Checkstyle and JaCoCo.

## The hand-in

The hand-in has two deliverables, as the project guideline asks:

- `ChinookAir-submission.zip` holds `ChinookAir.jar` and `ChinookAir-source.zip` (all the source files, `pom.xml`,
  `checkstyle.xml` and this README).
- `ChinookAir-design.pdf` is the design document (guideline section 7.1).

Two short guides may come with them: `ChinookAir-Submission-Guide.pdf` (where everything is, and what to check) and
`ChinookAir-Run-Guide.pdf` (step-by-step instructions to run and try the program). This README is enough on its own.

In the Git repository only: `make pdf` builds the design document (needs Tectonic or latexmk), `make guides` builds the
two guides, `make submission` rebuilds the design document, runs the tests and writes the two mandatory files to `dist/`,
and `make release` does all of that and adds the guides. `docs/manual-verification.md` is a checklist for trying the
program by hand.

## Troubleshooting

| Problem | What to do |
|---|---|
| `java` is not recognised | Install JDK 17 or newer and open a new terminal. |
| `UnsupportedClassVersionError` | The Java is older than 17. Check `java -version` and install a newer one. |
| `Unable to access jarfile` | The terminal is not in the folder with the jar. Use `cd` to go there first. |
| `HeadlessException` | There is no graphical desktop. Run the program on a computer with one. |
| "Invalid username or password" | Use the accounts above; passwords are case-sensitive. |
| No flights found | Demo flights start tomorrow. Try YYC to YVR on any day in the next 60 days; other routes fly on some days only. |
| The promotion does not appear | It shows once per month. Start with a new `-Dchinookair.db=` file to see it again. |
| "ChinookAir could not start" | The database file or folder cannot be written. Choose another path with `-Dchinookair.db=`. |
