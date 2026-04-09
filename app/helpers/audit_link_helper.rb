# frozen_string_literal: true

module AuditLinkHelper
  def render_audit_log_link(record)
    return unless policy(AuditLog).index?

    item_type = record.class.table_name
    item_id = record.id

    # If it's a User, we might want to filter by user_id in some contexts,
    # but for "View Logs" of a record, item_type/item_id is correct.

    link_to audit_logs_path(item_type: item_type, item_id: item_id),
            target: "_blank",
            rel: "noopener",
            class: "inline-flex items-center text-gray-500 hover:text-gray-800 transition-colors ml-2",
            title: "Ver logs de auditoria" do
      audit_icon_svg
    end
  end

  private

  def audit_icon_svg
    content_tag :svg, xmlns: "http://www.w3.org/2000/svg", fill: "none", viewBox: "0 0 24 24", stroke_width: "1.5",
                      stroke: "currentColor", class: "w-4 h-4" do
      tag.path(stroke_linecap: "round", stroke_linejoin: "round", d: "M12 6v6h4.5m4.5 0a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z")
    end
  end
end
