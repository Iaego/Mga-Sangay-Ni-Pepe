# Mga Sangay ni Pepe

*The Branches of José Rizal*: an interactive map of the people, works, societies and events connected to José Rizal, made as a research project for PI 100.

Every figure on the map is an entry from our research, and every line is a documented link between two of them, with the sources that back it. The page is styled after a 19th-century broadside.

## What you can do

- **Select a figure** to read its story, its connections and the sources behind them. Hover over one to light up who it is linked to. Drag to pan; scroll or pinch to zoom.
- **Search** by name, title or place. Words inside each story count too, and the highlighted result shows a preview.
- **Filter by kind**: people (circles), works (squares), circles and societies (hexagons) and events (diamonds).
- **Filter by section**: show or hide each part of the research, such as family, the Propaganda Movement or Freemasonry.
- **Follow his life** on the timeline from 1861 to 1896, or press play to watch the network grow. "All" also shows links with no year.

First-time visitors get a short guide; the **Guide** button replays it.

## How it works

```
React + D3 page  ──/api/graph──▶  Express API  ──▶  MySQL / MariaDB
   (Vite, port 5173)                (port 3001)        mga_sangay_ni_pepe
```

The research lives in a MySQL database. While you develop, a small Express server reads it and sends the whole graph to the page, and Vite forwards the page's `/api` requests to that server.

The hosted site needs neither. `npm run export` saves the database as `public/graph.json`, and the built site reads that file instead, so it can be served as plain files from any free host (see [Hosting](#hosting)).

## Running it

You need [Node.js](https://nodejs.org) 22.12 or newer and a MySQL or MariaDB server. On a Mac, [XAMPP](https://www.apachefriends.org) works: open `manager-osx`, go to **Manage Servers** and start **MySQL Database**.

1. Install the dependencies:

   ```bash
   npm install
   ```

2. Create the database and load the research. Run this from `src/database`:

   ```bash
   cd src/database
   mysql -u root -p < seed_all.sql
   ```

   With XAMPP, the client is not on your PATH and root has no password:

   ```bash
   /Applications/XAMPP/xamppfiles/bin/mysql -u root < seed_all.sql
   ```

   `seed_all.sql` drops and rebuilds the tables each time, so run it again whenever a seed file changes. Running `schema.sql` on its own leaves the tables empty, and the map shows nothing.

3. Copy `.env.example` to `.env` and fill in your MySQL login. `.env` is git-ignored, so the password stays on your machine.

4. Start the API and the site together:

   ```bash
   npm run dev
   ```

   Then open <http://localhost:5173>.

To open the site from a phone or another computer on the same Wi-Fi, use `npm run dev:host` instead and open the **Network** address it prints.

### Scripts

| Command | What it does |
|---|---|
| `npm run dev` | Starts the API and the site |
| `npm run dev:host` | The same, reachable from other devices on your network |
| `npm run dev:api` | Only the API |
| `npm run dev:web` | Only the site |
| `npm run export` | Saves the database as `public/graph.json`, the data the hosted site reads |
| `npm run build` | Builds the site into `dist/` |
| `npm run lint` | Checks the code with ESLint |

## The research data

`src/database/schema.sql` defines five tables:

- `entities`: people, works, organizations and events, each with a slug, a category, years and a short bio
- `relationships`: links between two entities, with a type, a label that reads as a sentence ("Paciano Rizal paid for the 1882 voyage to Spain of José Rizal") and a year
- `sources`, and `entity_sources` and `relationship_sources`, which tie citations to entities and links

Each file in `src/database/seeds/` holds one part of the research, and each becomes a section in the site's filter:

| File | Section |
|---|---|
| `01_rizal_and_works.sql` | Rizal and his works |
| `02_propaganda_movement.sql` | Propaganda Movement |
| `03_friends_and_scholars.sql` | Friends and scholars |
| `04_freemasonry.sql` | Freemasonry |
| `05_revolution_and_laliga.sql` | Revolution and La Liga |
| `06_retraction_controversy.sql` | The retraction |
| `07_trial_and_execution.sql` | Trial and execution |
| `08_family.sql` | Family |
| `09_uncles.sql` | Uncles |
| `10_teachers_and_mentors.sql` | Teachers and mentors |
| `11_influences.sql` | Influences |
| `12_romantic_partners.sql` | Romantic partners |
| `13_essays_and_letters.sql` | Essays and letters |

Notes for anyone editing the seeds:

- **Load order matters.** A file can only link to entities from files before it; each file's header says which ones it needs.
- **Typos fail loudly.** A misspelled slug makes the load stop with "Column 'source_id' cannot be null" (or `target_id`, `entity_id`). Fix the slug in that column and rerun `seed_all.sql`.
- **Years marked `-- year added:`** were not in our research documents. Each comment says where the year comes from; confirm it before relying on it. A link with no year (`NULL`) appears only at "All".
- **Sources marked "weak source"** should be checked against a stronger one.

### Adding a seed file

1. Create the next numbered file in `src/database/seeds/`, using an existing one as a template, and give its entities a new `category`.
2. Add a `SOURCE seeds/<file>.sql;` line to the end of `seed_all.sql`, and rerun it.
3. Add the category to the `SECTIONS` list at the top of `src/lib/graph.js` to give it a proper name in the filter. Without this it still appears, named after the category.

## Hosting

The built site is plain files with no server or database, so any free static host works.

1. **Update the data.** After changing the seeds, reload the database (`seed_all.sql`) and run:

   ```bash
   npm run export
   ```

   This rewrites `public/graph.json`. Commit it: the hosted site shows whatever is in this file, not your database.

2. **Build it:**

   ```bash
   npm run build
   ```

   Everything to upload is now in `dist/`. Run `npm run preview` to check the build on your machine first.

3. **Put it online.** Pick one:

   - **Netlify or Cloudflare Pages** (recommended). Connect the GitHub repository, set the build command to `npm run build` and the output folder to `dist`. Every push then updates the site. Or, on Netlify, drag the `dist` folder onto its Deploys page.
   - **GitHub Pages.** Publish the contents of `dist/`, for example with a GitHub Actions workflow for static Vite sites.
   - **InfinityFree.** Upload the contents of `dist/` (not the folder itself) into `htdocs` with the file manager or FTP.

The site uses relative paths, so it also works from a subfolder, such as a GitHub Pages project address.

`npm run dev` still reads MySQL live through the API, so you can check changes before exporting.

## Project layout

```
mockup/               the original design mock-up (standalone HTML)
server/               Express API that reads the database, and export.js for graph.json
public/graph.json     the database snapshot the hosted site reads
src/
  App.jsx             loads the graph and holds the filters, timeline and panel state
  components/         the map (Graph), masthead, search, filters, timeline, reading panel, guide
  lib/graph.js        types, sections and the graph built from the API data
  data/milestones.js  captions shown on the timeline
  database/           schema.sql, seed_all.sql and the seed files
```

## Built with

[React](https://react.dev), [Vite](https://vite.dev), [D3](https://d3js.org) (force, zoom, drag), [Express](https://expressjs.com) and [mysql2](https://github.com/sidorares/node-mysql2). Type set in Abril Fatface, Alfa Slab One and Old Standard TT from Google Fonts.
