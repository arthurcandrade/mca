class SuppliersController < ApplicationController
  before_action :set_supplier, only: [ :show, :edit, :update ]

  def index
    @suppliers = Supplier.all
  end

  def show
    @new_contract = Contract.new(supplier: @supplier)
  end

  def new
    @supplier = Supplier.new
  end

  def create
    @supplier = Supplier.new(supplier_params)

    if @supplier.save
      respond_to do |format|
        format.html { redirect_to @supplier, notice: "Fornecedor criado com sucesso." }
        format.turbo_stream
      end
    else
      @suppliers = Supplier.all
      render :index, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @supplier.update(supplier_params)
      respond_to do |format|
        format.html { redirect_to suppliers_path, notice: "Fornecedor atualizado com sucesso." }
        format.turbo_stream
      end
    else
      came_from_index = request.referer&.end_with?(suppliers_path)
      if came_from_index
        @suppliers = Supplier.all
        render :index, status: :unprocessable_entity
      else
        @new_contract = @supplier.contracts.build
        render :show, status: :unprocessable_entity
      end
    end
  end



  private

  def set_supplier
    @supplier = Supplier.find(params[:id])
  end

  def supplier_params
    params.require(:supplier).permit(:name, :trade, :document_identifier)
  end
end
