# frozen_string_literal: true

module ContractPlansHelper
  def priority_level_badge_class(level)
    case level
    when "indefinido"
      "bg-white text-gray-800 border-gray-200"
    when "baixo"
      "bg-green-100 text-green-800 border-green-200"
    when "medio"
      "bg-yellow-100 text-yellow-800 border-yellow-200"
    when "alto"
      "bg-red-100 text-red-800 border-red-200"
    else
      "bg-gray-100 text-gray-800 border-gray-200"
    end
  end

  def contract_model_badge_class(model)
    case model
    when "indefinido"
      "bg-white text-gray-800 border-gray-200"
    when "contratacao"
      "bg-green-100 text-green-800 border-green-200"
    when "prorrogacao"
      "bg-yellow-100 text-yellow-800 border-yellow-200"
    else
      "bg-gray-100 text-gray-800 border-gray-200"
    end
  end

  def status_badge_class(status)
    case status
    when "indefinido"
      "bg-white text-gray-800 border-gray-200"
    when "andamento"
      "bg-blue-100 text-blue-800 border-blue-200"
    when "sobrestado"
      "bg-yellow-100 text-yellow-800 border-yellow-200"
    when "gestao"
      "bg-green-100 text-green-800 border-green-200"
    else
      "bg-gray-100 text-gray-800 border-gray-200"
    end
  end

  def step_badge_class(step)
    classes = {
      "indefinido" => "bg-white text-gray-800 border-gray-200",
      "planejamento_diligencia" => "bg-yellow-100 text-yellow-800 border-yellow-200",
      "apuracao_indice_reajuste" => "bg-green-100 text-green-800 border-green-200",
      "atesto_conveniencia_oportunidade" => "bg-blue-100 text-blue-800 border-blue-200",
      "orcamento_mapa_estimativo" => "bg-teal-100 text-teal-800 border-teal-200",
      "relatorio_contratacao" => "bg-indigo-100 text-indigo-800 border-indigo-200",
      "disponibilidade_orcamentaria" => "bg-green-100 text-green-800 border-green-200",
      "minuta_edital" => "bg-gray-100 text-gray-800 border-gray-200",
      "parecer_autorizacao" => "bg-gray-100 text-gray-800 border-gray-200",
      "selecao_fornecedor" => "bg-purple-100 text-purple-800 border-purple-200",
      "emissao_empenho" => "bg-green-100 text-green-800 border-green-200",
      "assinatura_contrato" => "bg-red-100 text-red-800 border-red-200"
    }
    classes[step] || "bg-gray-100 text-gray-800 border-gray-200"
  end
end
