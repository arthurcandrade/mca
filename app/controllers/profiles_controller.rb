# frozen_string_literal: true

class ProfilesController < ApplicationController
  def show
    @user = current_user
  end

  def edit
    @user = current_user
  end

  def update
    @user = current_user
    if perform_profile_update
      bypass_sign_in(@user) if password_fields_present?
      respond_to_profile_success
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def handle_successful_update
    bypass_sign_in(@user) if password_fields_present?
  end

  def perform_profile_update
    if password_fields_present?
      @user.update_with_password(profile_params_with_password)
    else
      @user.update_without_password(profile_params)
    end
  end

  def respond_to_profile_success
    respond_to do |format|
      format.html { redirect_to profile_path, notice: t(".success") }
      format.turbo_stream
    end
  end

  def password_fields_present?
    params[:user][:password].present? || params[:user][:password_confirmation].present?
  end

  def profile_params_with_password
    params.expect(user: %i[name password password_confirmation current_password])
  end

  def profile_params
    params.expect(user: [ :name ])
  end
end
