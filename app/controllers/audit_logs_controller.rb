# frozen_string_literal: true

class AuditLogsController < ApplicationController
  def index
    authorize :audit_log, :index?

    @q = build_query
    limit = params[:items].presence || 10
    @pagy, @audit_logs = pagy(@q, limit: limit)
  end

  def show
    @audit_log = AuditLog.find(params[:id])
    authorize @audit_log
  end

  def purge
    authorize :audit_log, :purge?
    cutoff_year = params[:cutoff_year].to_i

    if cutoff_year > 1900 && cutoff_year <= Date.current.year
      Audit::RetentionManager.prune_to_year(cutoff_year)
      redirect_to audit_logs_path, notice: t(".notice", year: cutoff_year)
    else
      redirect_to audit_logs_path, alert: t(".alert")
    end
  end

  private

  def build_query
    q = AuditLog.all
    q = filter_by_item(q)
    q = q.by_user_id(params[:user_id]) if params[:user_id].present?
    q = filter_between_dates(q)
    q = filter_by_request_id(q)
    q.order(created_at: :desc)
  end

  def filter_by_item(query)
    query = query.by_item_type(params[:item_type]) if params[:item_type].present?
    query = query.where(item_id: params[:item_id]) if params[:item_id].present?
    query
  end

  def filter_by_request_id(query)
    return query if params[:request_id].blank?

    query.where("metadata->>'request_id' = ?", params[:request_id])
  end

  def filter_between_dates(query)
    start_dt = parse_date(params[:start_date])
    end_dt = parse_date(params[:end_date])

    if start_dt.present? || end_dt.present?
      query.created_between(start_dt, end_dt)
    else
      query
    end
  end

  def parse_date(date_str)
    return nil if date_str.blank?

    begin
      Date.parse(date_str)
    rescue StandardError
      nil
    end
  end
end
