# frozen_string_literal: true

module Listable
  extend ActiveSupport::Concern

  included do
    include Pagy::Method
  end

  private

  def apply_listing_filters(relation)
    relation = apply_search_filter(relation)
    relation = apply_status_filter(relation)
    apply_sorting(relation)
  end

  def apply_search_filter(relation)
    return relation unless params[:q].present? && relation.respond_to?(:search)

    relation.search(params[:q])
  end

  def apply_status_filter(relation)
    return relation if params[:status].blank?

    status_scope = status_filter_map[params[:status]]
    return relation unless status_scope && relation.respond_to?(status_scope)

    relation.send(status_scope)
  end

  def status_filter_map
    {
      "active" => :active,
      "inactive" => :inactive,
      "in_execution" => :in_execution,
      "finished" => :finished,
      "status_andamento" => :status_andamento,
      "status_sobrestado" => :status_sobrestado,
      "status_gestao" => :status_gestao,
      "status_arquivo" => :status_arquivo
    }
  end

  def apply_sorting(relation)
    sort_column = params[:sort] || default_sort_column(relation)
    sort_direction = params[:direction] || default_sort_direction(relation)

    return relation unless valid_sort_column?(relation, sort_column)

    if sort_column == "status"
      apply_status_sorting(relation)
    else
      relation.order(build_sort_string(relation, sort_column, sort_direction))
    end
  end

  def build_sort_string(relation, column, direction)
    if relation.model.column_names.include?(column)
      "#{relation.model.table_name}.#{column} #{direction}"
    else
      "#{column} #{direction}"
    end
  end

  def valid_sort_column?(relation, column)
    relation.model.column_names.include?(column) ||
      relation.respond_to?(:ordered_by_active_and_process) ||
      relation.respond_to?(:ordered_by_active_and_name)
  end

  def apply_status_sorting(relation)
    if relation.respond_to?(:ordered_by_active_and_process)
      relation.ordered_by_active_and_process
    elsif relation.respond_to?(:ordered_by_active_and_name)
      relation.ordered_by_active_and_name
    else
      relation
    end
  end

  def default_sort_column(relation)
    relation.model.column_names.include?("name") ? "name" : "id"
  end

  def default_sort_direction(_relation)
    "asc"
  end

  def paginate(relation)
    limit = params[:items].presence || 10
    @pagy, records = pagy(relation, limit: limit)
    records
  end
end
