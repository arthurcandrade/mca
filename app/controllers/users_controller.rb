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

    return unless params[:purpose] == "select"

    render partial: "users/select_results",
           locals: { users: @users, frame_id: params[:frame_id], query: params[:q] }
  end

  def create
    initialize_user_with_password
    respond_to do |format|
      if @user.save
        assign_roles
        format.html { redirect_to users_path, notice: t(".create_success") }
        format.turbo_stream
      else
        prepare_index_data
        format.html { render :index, status: :unprocessable_content }
        format.turbo_stream { render status: :unprocessable_content }
      end
    end
  end

  def update
    respond_to do |format|
      if @user.update(user_params)
        format.html { redirect_to users_path, notice: t(".success") }
        format.turbo_stream
      else
        @users = policy_scope(User).includes(:roles)
        @users = apply_listing_filters(@users)
        @users = paginate(@users)
        @roles = Role.order(:name)
        format.html { render :index, status: :unprocessable_content }
        format.turbo_stream { render status: :unprocessable_content }
      end
    end
  end

  def activate
    if @user.role?("admin") && !current_user.role?("admin")
      redirect_to users_path, alert: t(".cannot_activate_admin")
    else
      @user.update(active: true)
      redirect_to users_path, notice: t(".activated")
    end
  end

  def deactivate
    if @user == current_user
      redirect_to users_path, alert: t(".cannot_deactivate_self")
    elsif @user.role?("admin") && !current_user.role?("admin")
      redirect_to users_path, alert: t(".cannot_deactivate_admin")
    else
      @user.update(active: false)
      redirect_to users_path, notice: t(".deactivated")
    end
  end

  def reset_password
    prefix = @user.email.split("@").first
    if @user.update(password: prefix, password_confirmation: prefix)
      redirect_to users_path, notice: t(".password_reset_success", prefix: prefix)
    else
      redirect_to users_path, alert: t(".password_reset_error")
    end
  end

  private

  def authorize_manager!
    return if current_user.role?("manager") || current_user.role?("admin")

    flash[:alert] = I18n.t("pundit.not_authorized")
    redirect_to root_path
  end

  def authorize_admin!
    return if current_user.role?("admin")

    flash[:alert] = I18n.t("pundit.not_authorized")
    redirect_to users_path
  end

  def user_params
    params.expect(user: [ :name, :email, :registration, :active, { role_ids: [] } ])
  end

  def set_user
    @user = User.find(params[:id])
  end

  def initialize_user_with_password
    @user = User.new(user_params.except(:role_id))
    prefix = @user.email.to_s.split("@").first
    @user.password = prefix
    @user.password_confirmation = prefix
  end

  def assign_roles
    role = Role.find_by(id: params[:user][:role_id])
    @user.roles << role if role
  end

  def prepare_index_data
    @users = policy_scope(User).includes(:roles)
    @users = apply_listing_filters(@users)
    @users = paginate(@users)
    @roles = Role.order(:name)
  end
end
