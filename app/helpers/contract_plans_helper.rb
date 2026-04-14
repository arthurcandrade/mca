# frozen_string_literal: true

module ContractPlansHelper
  def priority_level_badge_class(level)
    classes = {
      "indefinido" => "bg-white text-gray-800 border-gray-200",
      "baixo" => "bg-green-100 text-green-800 border-green-200",
      "medio" => "bg-yellow-100 text-yellow-800 border-yellow-200",
      "alto" => "bg-red-100 text-red-800 border-red-200"
    }
    classes[level] || "bg-gray-100 text-gray-800 border-gray-200"
  end

  def contract_model_badge_class(model)
    classes = {
      "indefinido" => "bg-white text-gray-800 border-gray-200",
      "contratacao" => "bg-green-100 text-green-800 border-green-200",
      "prorrogacao" => "bg-yellow-100 text-yellow-800 border-yellow-200",
      "aditivo" => "bg-blue-100 text-blue-800 border-blue-200",
      "outro" => "bg-red-100 text-red-800 border-red-200"
    }
    classes[model] || "bg-gray-100 text-gray-800 border-gray-200"
  end

  def status_badge_class(status)
    classes = {
      "indefinido" => "bg-white text-gray-800 border-gray-200",
      "andamento" => "bg-blue-100 text-blue-800 border-blue-200",
      "sobrestado" => "bg-yellow-100 text-yellow-800 border-yellow-200",
      "gestao" => "bg-green-100 text-green-800 border-green-200"
    }
    classes[status] || "bg-gray-100 text-gray-800 border-gray-200"
  end

  def step_badge_class(step)
    badge_steps[step] || "bg-gray-100 text-gray-800 border-gray-200"
  end

  private

  def badge_steps
    {
      "indefinido" => "bg-white text-gray-800 border-gray-200",
      "planejamento_diligencia" => "bg-yellow-100 text-yellow-800 border-yellow-200",
      "apuracao_indice_reajuste" => "bg-green-100 text-green-800 border-green-200",
      "atesto_conveniencia_oportunidade" => "bg-blue-100 text-blue-800 border-blue-200",
      **badge_steps_extended
    }
  end

  def badge_steps_extended
    {
      "orcamento_mapa_estimativo" => "bg-teal-100 text-teal-800 border-teal-200",
      "relatorio_contratacao" => "bg-indigo-100 text-indigo-800 border-indigo-200",
      "disponibilidade_orcamentaria" => "bg-green-100 text-green-800 border-green-200",
      "minuta_edital" => "bg-gray-100 text-gray-800 border-gray-200",
      "parecer_autorizacao" => "bg-gray-100 text-gray-800 border-gray-200",
      "selecao_fornecedor" => "bg-purple-100 text-purple-800 border-purple-200",
      "emissao_empenho" => "bg-green-100 text-green-800 border-green-200",
      "assinatura_contrato" => "bg-red-100 text-red-800 border-red-200"
    }
  end
end
