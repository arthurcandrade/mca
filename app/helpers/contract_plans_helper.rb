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
    when "arquivo"
      "bg-gray-100 text-gray-800 border-gray-200"
    else
      "bg-gray-100 text-gray-800 border-gray-200"
    end
  end

  def step_badge_class(step)
    case step
    when "indefinido" # 0
      "bg-white text-gray-800 border-gray-200"
    when "planejamento_diligencia" # 1
      "bg-yellow-100 text-yellow-800 border-yellow-200"
    when "apuracao_indice_reajuste" # 2
      "bg-green-100 text-green-800 border-green-200"
    when "atesto_conveniencia_oportunidade" # 3
      "bg-blue-100 text-blue-800 border-blue-200"
    when "orcamento_mapa_estimativo" # 4
      "bg-teal-100 text-teal-800 border-teal-200"
    when "relatorio_contratacao" # 5
      "bg-indigo-100 text-indigo-800 border-indigo-200"
    when "disponibilidade_orcamentaria" # 6
      "bg-green-100 text-green-800 border-green-200"
    when "minuta_edital" # 7
      "bg-gray-100 text-gray-800 border-gray-200"
    when "parecer_autorizacao" # 8
      "bg-gray-100 text-gray-800 border-gray-200"
    when "selecao_fornecedor" # 9
      "bg-purple-100 text-purple-800 border-purple-200"
    when "emissao_empenho" # 10
      "bg-green-100 text-green-800 border-green-200"
    when "assinatura_contrato" # 11
      "bg-red-100 text-red-800 border-red-200"
    else
      "bg-gray-100 text-gray-800 border-gray-200"
    end
  end
end
