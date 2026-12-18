
# Tabiğat.kz

Browse the wild species people have observed around Almaty, read about each one, and keep a list of the ones you've spotted.

**Done by:** Railan

## API

[iNaturalist API v1](https://api.inaturalist.org/v1/docs/): public, no key needed.

| Endpoint | Used for |
|---|---|
| `GET /observations/species_counts` | The Explore list: species observed within 50 km of Almaty, with search (`q`, `search_on=names`), group (`iconic_taxa`) and photos-only filters |
| `GET /taxa/{id}` | The detail screen: Wikipedia summary and family |

## Screenshots

| Explore | Loading | Error |
|---|---|---|
| ![Explore](Screenshots/explore.png) | ![Loading](Screenshots/loading.png) | ![Error](Screenshots/error.png) |

| Detail | Filter & sort | Spotted | Launch screen |
|---|---|---|---|
| ![Detail](Screenshots/detail.png) | ![Filter](Screenshots/filter.png) | ![Spotted](Screenshots/spotted.png) | ![Launch](Screenshots/launch.png) |

## Swift packages

| Package | Why |
|---|---|
| [Kingfisher](https://github.com/onevcat/Kingfisher) | Loads species photos with memory and disk caching, downsamples them to the cell size, and cancels downloads when a cell is reused, so a row never shows another species' photo after scrolling. |

## Settings

Scheme arguments `-mockData` (offline sample data) and `-mockError` (error state) are under Edit Scheme -> Run -> Arguments.
