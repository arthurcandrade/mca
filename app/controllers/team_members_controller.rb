class TeamMembersController < ApplicationController
  before_action :set_team_member, only: [ :edit, :update, :activate, :deactivate ]

  def index
    @query = params[:q]

    base_scope = TeamMember.includes(:job_title, :department).order(active: :desc, name: :asc)
    base_scope = base_scope.where(active: true) if params[:purpose] == "select"

    if @query.present?
      @team_members = base_scope.where("name ILIKE :q OR registration ILIKE :q OR email ILIKE :q", q: "%#{@query}%").limit(20)
    else
      @team_members = params[:purpose] == "select" ? base_scope.limit(10) : base_scope.all
    end

    if params[:purpose] == "select"
      render partial: "team_members/select_results", locals: { team_members: @team_members, frame_id: params[:frame_id], query: @query }
    end
  end

  def new
    authorize TeamMember
    @team_member = TeamMember.new(name: params[:name])
  end

  def create
    authorize TeamMember
    @team_member = TeamMember.new(team_member_params)

    respond_to do |format|
      if @team_member.save
        format.turbo_stream { flash.now[:notice] = "Colaborador cadastrado com sucesso." }
        format.html do
          return_path = params[:return_to].presence || team_members_path
          redirect_to return_path, notice: "Colaborador cadastrado com sucesso."
        end
      else
        format.turbo_stream { render :new, status: :unprocessable_entity }
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def edit
    authorize @team_member
  end

  def update
    authorize @team_member
    respond_to do |format|
      if @team_member.update(team_member_params)
        format.turbo_stream { flash.now[:notice] = "Colaborador atualizado com sucesso." }
        format.html { redirect_to team_members_path, notice: "Colaborador atualizado com sucesso." }
      else
        format.turbo_stream { render :edit, status: :unprocessable_entity }
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def activate
    authorize @team_member
    @team_member.update(active: true)
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace(view_context.dom_id(@team_member), partial: "team_members/team_member_row", locals: { member: @team_member }) }
      format.html { redirect_to team_members_path, notice: "Colaborador ativado com sucesso." }
    end
  end

  def deactivate
    authorize @team_member
    @team_member.update(active: false)
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace(view_context.dom_id(@team_member), partial: "team_members/team_member_row", locals: { member: @team_member }) }
      format.html { redirect_to team_members_path, notice: "Colaborador desativado com sucesso." }
    end
  end

  private

  def set_team_member
    @team_member = TeamMember.find(params[:id])
  end

  def team_member_params
     params.require(:team_member).permit(:name, :registration, :email, :job_title_id, :department_id)
  end
end
