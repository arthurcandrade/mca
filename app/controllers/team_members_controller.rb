# frozen_string_literal: true

class TeamMembersController < ApplicationController
  include Listable

  before_action :set_team_member, only: %i[edit update activate deactivate]

  def index
    @team_members = policy_scope(TeamMember).includes(:job_title, :department)
    @team_members = apply_listing_filters(@team_members)

    if params[:purpose] == "select"
      authorize TeamMember, :select?
      @team_members = @team_members.limit(20)
      render partial: "team_members/select_results",
             locals: { team_members: @team_members, frame_id: params[:frame_id], query: params[:q] }
    else
      authorize TeamMember
      @team_members = paginate(@team_members)
    end
  end

  def new
    authorize TeamMember
    @team_member = TeamMember.new(name: params[:name])
  end

  def edit
    authorize @team_member
  end

  def create
    authorize TeamMember
    @team_member = TeamMember.new(team_member_params)

    if @team_member.save
      respond_to_save_success(team_members_return_path, t(".create.success"))
    else
      respond_to_save_failure(:new)
    end
  end

  def respond_to_save_success(path, message)
    respond_to do |format|
      format.turbo_stream { flash.now[:notice] = message }
      format.html { redirect_to path, notice: message }
    end
  end

  def respond_to_save_failure(template)
    respond_to do |format|
      format.html { render template, status: :unprocessable_content }
      format.turbo_stream do
        if request.headers["Turbo-Frame"] == "team_member_form"
          render turbo_stream: turbo_stream.replace("team_member_form",
                                                    partial: "form",
                                                    locals: { team_member: @team_member }),
                 status: :unprocessable_content
        else
          render template, status: :unprocessable_content, formats: [ :html ]
        end
      end
    end
  end

  def update
    authorize @team_member
    if @team_member.update(team_member_params)
      respond_to_update_success
    else
      respond_to_save_failure(:edit)
    end
  end

  def respond_to_update_success
    respond_to do |format|
      format.turbo_stream { flash.now[:notice] = t(".update.success") }
      format.html { redirect_to team_members_path, notice: t(".update.success") }
    end
  end

  def activate
    authorize @team_member
    @team_member.update(active: true)
    respond_to do |format|
      format.turbo_stream { render_record_replace }
      format.html { redirect_to team_members_path, notice: t(".activate.success") }
    end
  end

  def deactivate
    authorize @team_member
    @team_member.update(active: false)
    respond_to do |format|
      format.turbo_stream { render_record_replace }
      format.html { redirect_to team_members_path, notice: t(".deactivate.success") }
    end
  end

  private

  def render_record_replace
    render turbo_stream: turbo_stream.replace(
      view_context.dom_id(@team_member),
      partial: "team_members/team_member",
      locals: { team_member: @team_member }
    )
  end

  def set_team_member
    @team_member = TeamMember.find(params[:id])
  end

  def team_member_params
    params.expect(team_member: %i[name registration email job_title_id department_id])
  end

  def team_members_return_path
    params[:return_to].presence || team_members_path
  end
end
