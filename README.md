# Nutrium Challenge

A full-stack application with a **Next.js** frontend and a **Rails API** backend.

## Prerequisites

Make sure the following are installed on your machine:

- [Docker](https://www.docker.com/)
- [Ruby](https://www.ruby-lang.org/) (3.3.6)
- [Rails](https://rubyonrails.org/)
- [Bundler](https://bundler.io/)
- [Node.js](https://nodejs.org/) and npm

## Getting Started

### 1. Create the development database

This starts a PostgreSQL container in Docker and prepares the database schema.

```bash
# Pass your OS as argument: mac, linux, or windows
./scripts/create-dev-db.sh mac
```

### 2. Seed the database

Populate the database with initial data:

```bash
./scripts/seed-db.sh
```

### 3. Run the application

Start the API and the web app in separate terminals:

```bash
# Terminal 1 — Rails API (runs on http://localhost:4000)
./scripts/bootstrap-api.sh

# Terminal 2 — Next.js app (runs on http://localhost:3000)
./scripts/bootstrap-web.sh
```

The web app will be available at [http://localhost:3000](http://localhost:3000).

## Database Design

![Database Design](docs/database-design.png)

The design follows a very traditional approach of leveraging the good things about a relational
database, thinking about scalability and separation of concerns accordingly to the business and technical requirements.
The image above itself is self-explanatory but below, I will comment on some specific decisions I made and why I made them.

### Enable search by nutritionist name by using pg_trgm

To tackle this requirement, was important to understand how would the user search by name. In this case, we would want to 
handle partial or full matches of the name. `pg_trgm` solves this problem very well because it breaks strings into sets of
consecutive characters. On top of that, POSTGRES offers the possibility to set a GIN (Generalized Inverted Index) that performs
better than the typical B-tree index by matching each trigram with all related rows.

### Enable search by location

Postgres has two extensions that allow us to leverage distance calculations:
- cube: provides a multi-dimensional data type. Required by earthdistance internally.
- models the Earth as a sphere and provides functions to calculate distances between points.

By adding the latitude/longitude as decimal rows to the nutritionist table, we can "code" our
way around of finding results by location:

```
ll_to_earth(lat, lng) - converts latitude/longitude into a 3D point
earth_distance(point1, point2) - calculates the distancein meters between two ll_to_earth points
earth_box(center, radius) - creates a cube around a point where we can implement the @> operator
to check if a location falls within the limits we pretend
```
In terms of scalability, this was the best decision since these implementations are offered natively
by Postgres, and it's a lightweight alternative to PostGIS. 

### Enable search by service

The service table has two properties that we can leverage for search: name and description. Using
both allows us to have better matches. For the `name` in specific, `pg_trgm` was the choice since
it's a very similar use case as the nutritionist name. For the `description`, `tsvector` was the best
option. We want to allow typos and missing words when it comes to service search since it can
increase user conversion. For this reason, using `tsvector` allows us to compare word stems instead
of only character sequences like it was with `pg_trgm`. Also `tsvector` ignores stop words like "the" or "and"
that can pollute results. This implementation also leaves us room for improvement since we could
leverage `tsrank` to improve the quality of our search.


### Internationalization

This concept is present all around the web app, since I made sure that translations were supported in a
scalable way and matching nutritionist results according to the user country were presented in an accurate
manner. But one of the key things that came to my mind was: "what if we have a foreigner that would
like to book an appointment not in their citizenship country because they are travelling or working abroad?".
Then it was clear to me that we should implement the `service_translations` table in order to allow that. It is
a "perk" feature but one very important since it allows multi-language searching no matter the country we are
looking for a nutritionist in. It's a feature that can potentially leverage the quality and reach of the product
in markets like the US.

### Timezone 
Timezones are not really a big concern in this app, however, since we are notifying the user by email, let's imagine
the following scenario: "I am in Texas and tomorrow I fly to work to New York and I would like to go this very well
rated nutritionist". Wouldn't it be nice to check your email and knowing that your appointment is at this hour at this
timezone and have peace of mind? Perhaps might seem unnecessary, but when dealing with customers and millions of users
the chances that someone ditches your app because of something small it's very big. So providing a really solid service
it's crucial, and that's why I decided to think and support this "edge case".


## Further development

A few things worth mentioning that could be part of this solution if it was something that would develop futher:

- One thing I was concerned about was to provide maximum flexibility to health professionals when it comes to their schedule,
hence the creation of the `nutritionist_schedules`. However, an important thing to add would be automatic support
for local holidays, depending on where the health professional is from. With the support of online appointments, the chances
that someone on the other side of the planet would book a nutritionist on a day off is not that low, so automatically
disabling the selection of those days on the UI would be something important to do.

- As the appointments table grows into millions of rows after years of the app being in production, indexes get larger 
and write operations slow down because index tree gets deeper. To tackle this, would be possibly to implement table partitioning
that is offered natively by postgres. Pagination alone would not solve the problem since even `selected` queries would 
be affected by the size of the index tree, and even though highly unlikely that a nutritionist would like to see past
appointments from 10 years ago, it's something that the app needs to be prepared to show at all times.



