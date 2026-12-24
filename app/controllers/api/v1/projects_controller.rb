# API controller for user projects.
class Api::V1::ProjectsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_project, only: [ :show, :destroy, :sync_hackatime ]

  # GET /api/v1/projects
  # Lists all projects for the current user.
  def index
    @projects = current_user.projects.order(created_at: :desc)
    render json: { projects: @projects.map { |p| project_response(p) } }
  end

  # GET /api/v1/projects/:id
  def show
    render json: { project: project_response(@project) }
  end

  # DELETE /api/v1/projects/:id
  def destroy
    if @project.status == "approved"
      render json: { error: "Cannot delete approved projects" }, status: :forbidden
      return
    end

    @project.destroy
    head :no_content
  end

  # POST /api/v1/projects/:id/sync_hackatime
  # Syncs hours from Hackatime for this project.
  def sync_hackatime
    unless @project.uses_hackatime?
      render json: { error: "Project not linked to Hackatime" }, status: :unprocessable_content
      return
    end

    if @project.sync_hackatime_hours!
      render json: { project: project_response(@project) }
    else
      render json: { error: "Failed to sync hours from Hackatime" }, status: :unprocessable_content
    end
  end

  private

  def set_project
    @project = current_user.projects.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Project not found" }, status: :not_found
  end

  def project_response(project)
    {
      id: project.id,
      name: project.name,
      description: project.description,
      status: project.status,
      code_url: project.code_url,
      playable_url: project.playable_url,
      screenshot_url: project.screenshot_url,
      hours: project.hours,
      approved_hours: project.approved_hours,
      submitted_at: project.submitted_at,
      reviewed_at: project.reviewed_at,
      created_at: project.created_at,
      hackatime_project_names: project.hackatime_project_names,
      uses_hackatime: project.uses_hackatime?
    }
  end
end
