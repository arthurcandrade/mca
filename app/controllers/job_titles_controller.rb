class JobTitlesController < ApplicationController
  include Listable
  before_action { authorize :parameter, policy_class: ParameterPolicy }
  before_action :set_job_title, only: %i[ update reactivate deactivate ]

  def index
    @job_titles = policy_scope(JobTitle, policy_class: ParameterPolicy)
    @job_titles = apply_listing_filters(@job_titles)
    @job_titles = paginate(@job_titles)
  end

  def create
    @job_title = JobTitle.new(job_title_params)

    respond_to do |format|
      if @job_title.save
        format.turbo_stream
      else
        format.turbo_stream { render status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @job_title.update(job_title_params)
        format.turbo_stream
      else
        format.turbo_stream { render status: :unprocessable_entity }
      end
    end
  end

  def reactivate
    if @job_title.update(active: true)
      respond_to do |format|
        format.turbo_stream
      end
    end
  end

  def deactivate
    if @job_title.update(active: false)
      respond_to do |format|
        format.turbo_stream
      end
    end
  end

  private
    def set_job_title
      @job_title = JobTitle.find(params[:id])
    end

    def job_title_params
      params.require(:job_title).permit(:name, :active)
    end
end
