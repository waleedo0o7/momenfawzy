# Momen Fawzy Interior Design

Production-ready static website for Momen Fawzy Interior Design, including the homepage, studio
profile, services, verified project portfolio, YouTube media gallery, contact page, and QR contact
tree.

## Requirements

- Node.js 22.22.3+, 24.16.0+, or 26.3.0+ (use an active LTS line)
- npm 10 or newer

## Commands

| Command                | Purpose                                        |
| ---------------------- | ---------------------------------------------- |
| `npm install`          | Install locked dependencies                    |
| `npm run dev`          | Start the local development server             |
| `npm run typecheck`    | Validate Astro templates and strict TypeScript |
| `npm run lint`         | Run ESLint                                     |
| `npm run format`       | Format supported files                         |
| `npm run format:check` | Verify formatting without changing files       |
| `npm run build`        | Generate the static production build in `dist` |
| `npm run preview`      | Preview the production build locally           |
| `npm run validate`     | Run the complete quality gate                  |

## Production URL

The approved production origin is `https://momenfawzy.com`. Canonical URLs and the sitemap use this
origin by default. `SITE_URL` can override it for a different deployment.

## Content boundary

Projects and media use typed Astro content collections under `src/content`. Application code should
read them through `src/lib/content`, keeping presentation independent from the storage mechanism and
reducing the cost of a future CMS migration.

## Routes

- `/`
- `/about/`
- `/services/`
- `/projects/`
- `/media-center/`
- `/contact/`
- `/contact-tree/` (QR utility page, intentionally excluded from search indexing)
- `/projects/[slug]/` for non-draft entries in the Projects collection

Public marketing pages are indexable. Project detail routes are generated only for verified,
published projects.

## Homepage content

The homepage reads verified featured projects and published media through `src/lib/content`. All
production-facing architectural imagery is sourced from the approved project asset library. The
founder portrait is processed by Astro from the local source asset.

## Deployment

### GitHub Actions and cPanel

Push to `main`, then wait for **Publish cPanel branch** in GitHub Actions to finish successfully.
The workflow validates the site and updates `cpanel` when the build changes. That branch contains
the ready-to-serve files under `site/` and the root `.cpanel.yml` deployment recipe. GitHub Actions
does not update the live site. The host serves static files and does not need Node.js.

**One-time setup**

1. Back up the existing `public_html` files, including hidden files such as `.htaccess`.
2. After the first successful workflow run, open **cPanel → Git Version Control → Create**.
   Enable **Clone a Repository**, use `https://github.com/waleedo0o7/momenfawzy.git` as the clone
   URL, and choose a path outside `public_html`, such as `repositories/momenfawzy` in the cPanel
   account's home directory. For a private repository, have the host configure authenticated Git
   access before cloning.
3. Open **Manage → Basic Information**, select `cpanel` under **Checked-Out Branch**, then click
   **Update**. Verify that `cpanel` is the currently checked-out branch.

**Publish a release**

1. In **Manage → Pull or Deploy**, click **Update from Remote**. Confirm that **HEAD Commit**
   matches the intended commit on the GitHub `cpanel` branch.
2. Click **Deploy HEAD Commit**. Check that **Last Deployed SHA** matches that commit, then open
   the homepage and a changed route on the live site.

The recipe copies the contents of `site/`, including `.htaccess`, into the account's existing
`public_html`. It overwrites matching files and leaves older files in place. The `.htaccess`
sets cache rules for HTML and fingerprinted assets and enables compression when Apache supports it.

See the [cPanel Git Version Control guide](https://docs.cpanel.net/cpanel/files/git-version-control/)
for the Git interface and deployment status fields.

## Typography

The provisional display and body families are self-hosted variable builds of Cormorant Garamond and
Manrope. Both are OFL-licensed and limited to their Latin subsets. Their semantic family tokens can
be replaced centrally in `src/styles/tokens.css` after final brand approval.
