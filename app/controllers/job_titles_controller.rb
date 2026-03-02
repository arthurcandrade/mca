class JobTitlesController < ApplicationController
  before_action :set_job_title, only: %i[ update reactivate ]

  def create
    @job_title = JobTitle.new(job_title_params)

    if @job_title.save
      respond_to do |format|
        format.turbo_stream
      end
    end
  end

  def update
    if @job_title.update(job_title_params)
      respond_to do |format|
        format.turbo_stream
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

  private
    def set_job_title
      @job_title = JobTitle.find(params[:id])
    end

    def job_title_params
      params.require(:job_title).permit(:name, :active)
    end
end
