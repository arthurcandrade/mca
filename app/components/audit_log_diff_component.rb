# frozen_string_literal: true

class AuditLogDiffComponent < ViewComponent::Base
  def initialize(log:)
    @log = log
    @diffs = if @log.event == "INSERT"
               generate_diff({}, @log.object_after || {})
             elsif @log.event == "DELETE"
               generate_diff(@log.object_before || {}, {})
             else
               generate_diff(@log.object_before || {}, @log.object_after || {})
             end
  end

  private

  def generate_diff(before, after)
    keys = (before.keys + after.keys).uniq
    keys.filter_map do |key|
      build_diff_item(key, before[key], after[key])
    end
  end

  def build_diff_item(key, val_before, val_after)
    return nil if val_before == val_after

    { key: key, before: val_before, after: val_after }
  end

  def format_value(value)
    if value.is_a?(Hash) || value.is_a?(Array)
      JSON.pretty_generate(value)
    else
      value.to_s
    end
  end
end
