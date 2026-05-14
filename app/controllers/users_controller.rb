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
    if @user.save
      assign_roles
      respond_with_user_update(t(".create_success"), replace: false, prepend: true)
    else
      handle_create_failure
    end
  end

  def update
    if @user.update(user_params)
      respond_with_user_update(t(".success"))
    else
      handle_create_failure
    end
  end

  def activate
    if @user.role?("admin") && !current_user.role?("admin")
      respond_with_user_update(t(".cannot_activate_admin"), type: :alert, replace: false)
    else
      @user.update(active: true)
      respond_with_user_update(t(".activated"))
    end
  end

  def deactivate
    if @user == current_user
      respond_with_user_update(t(".cannot_deactivate_self"), type: :alert, replace: false)
    elsif @user.role?("admin") && !current_user.role?("admin")
      respond_with_user_update(t(".cannot_deactivate_admin"), type: :alert, replace: false)
    else
      @user.update(active: false)
      respond_with_user_update(t(".deactivated"))
    end
  end

  def reset_password
    prefix = @user.email.split("@").first
    if @user.update(password: prefix, password_confirmation: prefix)
      respond_with_user_update(t(".password_reset_success", prefix: prefix))
    else
      respond_with_user_update(t(".password_reset_error"), type: :alert, replace: false)
    end
  end

  private

  def respond_with_user_update(message, type: :notice, path: users_path, replace: true, prepend: false)
    flash.now[type] = message
    respond_to do |format|
      format.html { redirect_to path, type => message }
      format.turbo_stream { render turbo_stream: build_user_update_streams(replace, prepend) }
    end
  end

  # rubocop:disable Metrics/AbcSize
  def build_user_update_streams(replace, prepend)
    streams = [ turbo_stream.update("flash-messages", partial: "shared/flash_messages") ]
    streams << turbo_stream.replace(@user) if replace && @user&.persisted?

    if prepend && @user&.persisted?
      streams << turbo_stream.prepend("users_tbody", @user)
      streams << turbo_stream.remove("users-empty-state")
    end

    streams << turbo_stream.append("flash-messages", view_context.content_tag(:script, "hideAllModals()"))
    streams
  end
  # rubocop:enable Metrics/AbcSize

  def handle_create_failure
    prepare_index_data
    respond_to do |format|
      format.html { render :index, status: :unprocessable_content }
      format.turbo_stream { render status: :unprocessable_content }
    end
  end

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
    set_default_password
  end

  def set_default_password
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
