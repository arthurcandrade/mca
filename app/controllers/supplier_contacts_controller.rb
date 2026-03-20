# frozen_string_literal: true

class SupplierContactsController < ApplicationController
  before_action :set_supplier
  before_action :set_supplier_contact, only: %i[edit update destroy]

  def index
    @supplier_contacts = @supplier.supplier_contacts.order(:name)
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
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace("supplier_contacts_list", partial: "supplier_contacts/list",
                                                           locals: { supplier: @supplier, supplier_contacts: @supplier.supplier_contacts.order(:name) }),
            turbo_stream.append("flash-messages",
                                helpers.render(::FlashComponent.new(type: "notice",
                                                                    message: "Contato criado com sucesso"))),
            turbo_stream.append("flash-messages",
                                %(<div data-controller="event-dispatcher" data-event-dispatcher-name-value="modal:hide-all"></div>).html_safe)
          ]
        end
        format.html { redirect_to supplier_supplier_contacts_path(@supplier), notice: "Contato criado com sucesso" }
      end
    else
      @supplier_contacts = @supplier.supplier_contacts.order(:name)
      render :index, status: :unprocessable_entity
    end
  end

  def update
    authorize @supplier_contact
    if @supplier_contact.update(supplier_contact_params)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace("supplier_contacts_list", partial: "supplier_contacts/list",
                                                           locals: { supplier: @supplier, supplier_contacts: @supplier.supplier_contacts.order(:name) }),
            turbo_stream.append("flash-messages",
                                helpers.render(::FlashComponent.new(type: "notice",
                                                                    message: "Contato atualizado com sucesso"))),
            turbo_stream.append("flash-messages",
                                %(<div data-controller="event-dispatcher" data-event-dispatcher-name-value="modal:hide-all"></div>).html_safe)
          ]
        end
        format.html { redirect_to supplier_supplier_contacts_path(@supplier), notice: "Contato atualizado com sucesso" }
      end
    else
      @supplier_contacts = @supplier.supplier_contacts.order(:name)
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @supplier_contact
    @supplier_contact.destroy!
    redirect_to supplier_supplier_contacts_path(@supplier), notice: "Contato removido com sucesso"
  end

  private

  def set_supplier
    @supplier = Supplier.find(params[:supplier_id])
  end

  def set_supplier_contact
    @supplier_contact = @supplier.supplier_contacts.find(params[:id])
  end

  def supplier_contact_params
    params.expect(supplier_contact: %i[name position phone_number email_address])
  end
end
