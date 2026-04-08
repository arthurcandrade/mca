# frozen_string_literal: true

class SupplierContactsController < ApplicationController
  include Listable

  before_action :set_supplier
  before_action :set_supplier_contact, only: %i[edit update destroy]

  def index
    contacts = @supplier.supplier_contacts.order(:name)
    contacts = contacts.search(params[:q]) if params[:q].present? && contacts.respond_to?(:search)
    @supplier_contacts = paginate(contacts)
  end

  def new
    @supplier_contact = @supplier.supplier_contacts.new
    authorize @supplier_contact
  end

  def edit
    authorize @supplier_contact
  end

  def create
    @supplier_contact = @supplier.supplier_contacts.new(supplier_contact_params)
    authorize @supplier_contact

    if @supplier_contact.save
      render_turbo_flash(t(".success"))
    else
      render_turbo_flash(nil, @supplier_contact.errors.full_messages.to_sentence)
    end
  end

  def update
    authorize @supplier_contact
    if @supplier_contact.update(supplier_contact_params)
      render_turbo_flash(t(".success"))
    else
      render_turbo_flash(nil, @supplier_contact.errors.full_messages.to_sentence)
    end
  end

  def destroy
    authorize @supplier_contact
    @supplier_contact.destroy!
    redirect_to supplier_supplier_contacts_path(@supplier), notice: t(".success")
  end

  private

  def set_supplier
    @supplier = Supplier.find(params[:supplier_id])
  end

  def set_supplier_contact
    @supplier_contact = @supplier.supplier_contacts.find(params[:id])
  end

  def render_create_success
    render_turbo_flash(t("supplier_contacts.create.success"))
  end

  def render_update_success
    render_turbo_flash(t("supplier_contacts.update.success"))
  end

  def render_turbo_flash(message)
    prepare_contacts_data
    frame_html = build_frame_html(@supplier_contacts)

    render turbo_stream: [
      turbo_stream.update("supplier_contacts", frame_html),
      turbo_stream_flash(message),
      turbo_stream_hide_modal
    ]
  end

  def prepare_contacts_data
    limit = params[:items].presence || 10
    @pagy, @supplier_contacts = pagy(@supplier.supplier_contacts.order(:name), limit: limit)
  end

  def turbo_stream_flash(message)
    turbo_stream.append("flash-messages",
                        helpers.render(::FlashComponent.new(type: "notice", message: message)))
  end

  def turbo_stream_hide_modal
    turbo_stream.append("flash-messages",
                        helpers.content_tag(:div, nil, data: { controller: "event-dispatcher",
                                                               event_dispatcher_name_value: "modal:hide-all" }))
  end

  def build_frame_html(contacts)
    helpers.render(
      partial: "supplier_contacts/contacts_frame",
      locals: { supplier: @supplier, supplier_contacts: contacts, pagy: @pagy },
      formats: [ :html ]
    )
  end

  def supplier_contact_params
    params.expect(supplier_contact: %i[name position phone_number email_address])
  end
end
