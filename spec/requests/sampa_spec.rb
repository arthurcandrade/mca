# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Public Sampa Dashboard", type: :request do
  describe "GET /sampa" do
    it "returns success without authentication" do
      get "/sampa"
      expect(response).to have_http_status(:ok)
    end

    it "renders the SAMPA title" do
      get "/sampa"
      expect(response.body).to include("SAMPA")
      expect(response.body).to include("Sistema de Análise e Monitoramento do Planejamento de Aquisições")
    end

    it "contains the kanban board container" do
      get "/sampa"
      expect(response.body).to include('id="kanban-board"')
    end

    it "contains the atividades list container" do
      get "/sampa"
      expect(response.body).to include('id="atividades-list"')
    end

    it "points to the local API" do
      get "/sampa"
      expect(response.body).to include("const apiUrl = '/sampa/data';")
    end
  end

  describe "GET /sampa/data" do
    it "returns success without authentication" do
      get "/sampa/data"
      expect(response).to have_http_status(:ok)
    end

    it "returns JSON content type" do
      get "/sampa/data"
      expect(response.content_type).to include("application/json")
    end

    it "serializes identification fields" do
      create(:contract_plan, step: 1)
      get "/sampa/data"
      item = response.parsed_body.first

      aggregate_failures do
        expect(item["ID"]).to be_present
        expect(item["Categoria/Etapa"]).to be_present
        expect(item["Tipo"]).to be_present
        expect(item["Status"]).to be_present
      end
    end

    it "serializes content and tracking fields" do
      plan = create(:contract_plan, process: "202500001", step: 1)
      get "/sampa/data"
      item = response.parsed_body.first

      aggregate_failures do
        expect(item["Processo Administrativo"]).to eq(plan.process)
        expect(item["Andamento - Objeto resumido"]).to eq(plan.object_name)
        expect(item["Demanda"]).to eq(plan.description)
        expect(item["Pendência"]).to eq(plan.pendency_description)
        expect(item).to include("Duração (dias)", "Mesma Etapa", "Mesma Etapa (dias)")
        expect(item["Item no Plano de Contratações"]).to eq(plan.pca_code)
      end
    end

    it "serializes SAMPA status fields with legacy Portuguese keys" do
      create(:contract_plan, status: :andamento, step: 1)
      get "/sampa/data"

      item = response.parsed_body.first

      aggregate_failures do
        expect(item).to have_key("Integrantes")
        expect(item).to have_key("OD")
        expect(item).to have_key("ETP")
        expect(item).to have_key("AR")
        expect(item).to have_key("TR")
        expect(item).to have_key("AM")
      end
    end
  end
end
