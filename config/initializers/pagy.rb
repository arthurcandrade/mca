# Pagy initializer
# See: https://ddnexus.github.io/pagy/docs/api/initializer

require "pagy/extras/overflow"

# Pagy 9.0+ uses :limit instead of :items
Pagy::DEFAULT[:limit] = 20
Pagy::DEFAULT[:overflow] = :last_page
