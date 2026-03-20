# frozen_string_literal: true

class UsersController < ApplicationController
  include Listable

  before_action :authenticate_user!
  before_action :authorize_admin!, only: %i[update activate deactivate reset_password]
  before_action :set_user, only: %i[update activate deactivate reset_password]

  def index
    authorize User
    @users = policy_scope(User).includes(:roles)
    @users = apply_listing_filters(@users)
    @users = paginate(@users)
  end

  def create
    @user = User.new(user_params.except(:role_id))
    prefix = @user.email.to_s.split("@").first
    @user.password = prefix
    @user.password_confirmation = prefix

    respond_to do |format|
      if @user.save
        role = Role.find_by(id: params[:user][:role_id])
        @user.roles << role if role

        format.html { redirect_to users_path, notice: "Usuário criado com sucesso com a senha padrão." }
        format.turbo_stream
      else
        @users = policy_scope(User).includes(:roles)
        @users = apply_listing_filters(@users)
        @users = paginate(@users)
        @roles = Role.order(:name)
        format.html { render :index, status: :unprocessable_entity }
        format.turbo_stream { render :index, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @user.update(user_params)
        format.html { redirect_to users_path, notice: "Usuário atualizado com sucesso." }
        format.turbo_stream
      else
        @users = policy_scope(User).includes(:roles)
        @users = apply_listing_filters(@users)
        @users = paginate(@users)
        @roles = Role.order(:name)
        format.html { render :index, status: :unprocessable_entity }
        format.turbo_stream { render :index, status: :unprocessable_entity }
      end
    end
  end

  def activate
    if @user.has_role?("admin") && !current_user.has_role?("admin")
      redirect_to users_path, alert: "Você não tem permissão para ativar um Administrador."
    else
      @user.update(active: true)
      redirect_to users_path, notice: "Usuário ativado com sucesso."
    end
  end

  def deactivate
    if @user == current_user
      redirect_to users_path, alert: "Você não pode desativar seu próprio usuário."
    elsif @user.has_role?("admin") && !current_user.has_role?("admin")
      redirect_to users_path, alert: "Você não tem permissão para desativar um Administrador."
    else
      @user.update(active: false)
      redirect_to users_path, notice: "Usuário desativado com sucesso."
    end
  end

  def reset_password
    prefix = @user.email.split("@").first
    if @user.update(password: prefix, password_confirmation: prefix)
      redirect_to users_path, notice: "Senha redefinida com sucesso para o padrão temporário (#{prefix})."
    else
      redirect_to users_path, alert: "Erro ao redefinir a senha do usuário."
    end
  end

  private

  def authorize_manager!
    return if current_user.has_role?("manager") || current_user.has_role?("admin")

    flash[:alert] = I18n.t("pundit.not_authorized")
    redirect_to root_path
  end

  def authorize_admin!
    return if current_user.has_role?("admin")

    flash[:alert] = I18n.t("pundit.not_authorized")
    redirect_to users_path
  end

  def user_params
    params.expect(user: [ :name, :email, :registration, :active, { role_ids: [] } ])
  end

  def set_user
    @user = User.find(params[:id])
  end
end
