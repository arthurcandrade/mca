require "pagy"
require "pagy/toolbox/paginators/offset"
require "pagy/toolbox/helpers/support/series"
require "pagy/extras/items"

Pagy::OPTIONS[:limit] = 10
Pagy::OPTIONS[:items_param] = :items
Pagy::OPTIONS[:raise_range_error] = true
