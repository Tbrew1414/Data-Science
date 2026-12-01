library(tidyverse)


netflix <- read_csv("netflix_titles.csv")
titles <- read_csv("titles.csv")


tv_netflix <- netflix |>
  filter(type == "TV Show") |>
  mutate(new_title = title |>
      str_to_lower()|>
      str_replace_all("&", " and ") |>
      str_replace_all("[[:punct:]]", " ") |>
      str_squish()) |>
  filter(!is.na(new_title), new_title != "")

tv_titles <- titles |>
  filter(type == "SHOW") |>
  mutate(
    new_title = title |>
      str_to_lower() |>
      str_replace_all("&", " and ") |>
      str_replace_all("[[:punct:]]", " ") |>
      str_squish()) |>
  filter(
    !is.na(new_title),
    new_title != "",
    !is.na(imdb_score))


tv_titles <- tv_titles |>
  select(
    new_title,
    release_year,
    imdb_id,
    imdb_score,
    imdb_votes)

tv_netflix <- tv_netflix |>
  distinct()

tv_titles <- tv_titles |>
  distinct()


netflix_combined <- tv_netflix |>
  inner_join(
    tv_titles,
    by = "new_title",
    suffix = c("_netflix", "_imdb"),
    relationship = "many-to-many")



netflix_combined
ggplot(data = netflix_combined, aes(x = imdb_score)) +
  geom_histogram(binwidth = 0.5) +
  labs( title = "IMDb Scores for Netflix TV Shows",x = "IMDb Score",
    y = "Number of TV Shows")

write_csv(netflix_combined, "netflix_combined.csv")
