# frozen_string_literal: true

module Listable
  extend ActiveSupport::Concern

  included do
    include Pagy::Method
  end

  private

  def apply_listing_filters(relation)
    relation = relation.search(params[:q]) if params[:q].present? && relation.respond_to?(:search)

    if params[:status].present?
      case params[:status]
      when "active"
        relation = relation.active if relation.respond_to?(:active)
      when "inactive"
        relation = relation.inactive if relation.respond_to?(:inactive)
      when "in_execution"
        relation = relation.in_execution if relation.respond_to?(:in_execution)
      when "finished"
        relation = relation.finished if relation.respond_to?(:finished)
      when "status_andamento"
        relation = relation.status_andamento if relation.respond_to?(:status_andamento)
      when "status_sobrestado"
        relation = relation.status_sobrestado if relation.respond_to?(:status_sobrestado)
      when "status_gestao"
        relation = relation.status_gestao if relation.respond_to?(:status_gestao)
      when "status_arquivo"
        relation = relation.status_arquivo if relation.respond_to?(:status_arquivo)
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

  def default_sort_direction(_relation)
    "asc"
  end

  def paginate(relation)
    # Using explicit syntax for Pagy v43+
    @pagy, records = pagy(relation)
    records
  end
end
