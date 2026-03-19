module Listable
  extend ActiveSupport::Concern

  included do
    include Pagy::Method
  end

  private

  def apply_listing_filters(relation)
    relation = relation.search(params[:q]) if params[:q].present? && relation.respond_to?(:search)

    # Allowlist status methods to prevent Brakeman Dangerous Send (IDOR/RCE risk)
    # We use a set for O(1) lookup and clarity.
    allowed_statuses = Set.new(%w[
      active inactive in_execution finished
      status_andamento status_sobrestado status_gestao status_arquivo
    ])

    if params[:status].present? && allowed_statuses.include?(params[:status])
      if relation.respond_to?(params[:status])
        relation = relation.send(params[:status])
      end
    end

    sort_column = params[:sort] || default_sort_column(relation)
    sort_direction = params[:direction] || default_sort_direction(relation)

    if relation.model.column_names.include?(sort_column) || relation.respond_to?(:ordered_by_active_and_process) || relation.respond_to?(:ordered_by_active_and_name)
      if sort_column == "status"
        if relation.respond_to?(:ordered_by_active_and_process)
          relation = relation.ordered_by_active_and_process
        elsif relation.respond_to?(:ordered_by_active_and_name)
          relation = relation.ordered_by_active_and_name
        end
      else
        relation = relation.order("#{sort_column} #{sort_direction}")
      end
    end

    relation
  end

  def default_sort_column(relation)
    relation.model.column_names.include?("name") ? "name" : "id"
  end

  def default_sort_direction(relation)
    "asc"
  end

  def paginate(relation)
    @pagy, records = pagy(:offset, relation)
    records
  end
end
