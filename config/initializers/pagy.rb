# Pagy v43+ initializer
# Core is lightweight. Paginators and helpers are loaded as needed or explicitly.
require "pagy"
require "pagy/toolbox/paginators/offset"
require "pagy/toolbox/helpers/support/series"

Pagy::OPTIONS[:limit] = 20
Pagy::OPTIONS[:raise_range_error] = true
