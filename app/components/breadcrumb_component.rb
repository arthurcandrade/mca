# frozen_string_literal: true

class BreadcrumbComponent < ViewComponent::Base
  def initialize(breadcrumbs:)
    @breadcrumbs = breadcrumbs
  end

  def render?
    @breadcrumbs&.any?
  end
end
