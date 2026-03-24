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
    diffs = []

    keys.each do |key|
      val_before = before[key]
      val_after = after[key]

      next unless val_before != val_after

      diffs << {
        key: key,
        before: val_before,
        after: val_after
      }
    end

    diffs
  end

  def format_value(value)
    if value.is_a?(Hash) || value.is_a?(Array)
      JSON.pretty_generate(value)
    else
      value.to_s
    end
  end
end
