# frozen_string_literal: true

module ContractPlansHelper
  BADGE_BASE_CLASSES = "inline-flex items-center px-2 py-1 rounded-md text-xs font-medium ring-1 ring-inset"

  def priority_level_badge_class(level)
    classes = {
      "indefinido" => "#{BADGE_BASE_CLASSES} bg-gray-50 text-gray-700 ring-gray-600/20",
      "baixo" => "#{BADGE_BASE_CLASSES} bg-green-50 text-green-700 ring-green-600/20",
      "medio" => "#{BADGE_BASE_CLASSES} bg-yellow-50 text-yellow-700 ring-yellow-600/20",
      "alto" => "#{BADGE_BASE_CLASSES} bg-red-50 text-red-700 ring-red-600/10"
    }
    classes[level] || "#{BADGE_BASE_CLASSES} bg-gray-50 text-gray-700 ring-gray-600/20"
  end

  def contract_model_badge_class(model)
    classes = {
      "indefinido" => "#{BADGE_BASE_CLASSES} bg-gray-50 text-gray-700 ring-gray-600/20",
      "contratacao" => "#{BADGE_BASE_CLASSES} bg-green-50 text-green-700 ring-green-600/20",
      "prorrogacao" => "#{BADGE_BASE_CLASSES} bg-yellow-50 text-yellow-700 ring-yellow-600/20",
      "aditivo" => "#{BADGE_BASE_CLASSES} bg-blue-50 text-blue-700 ring-blue-600/20",
      "outro" => "#{BADGE_BASE_CLASSES} bg-red-50 text-red-700 ring-red-600/10"
    }
    classes[model] || "#{BADGE_BASE_CLASSES} bg-gray-50 text-gray-700 ring-gray-600/20"
  end

  def status_badge_class(status)
    classes = {
      "indefinido" => "#{BADGE_BASE_CLASSES} bg-gray-50 text-gray-700 ring-gray-600/20",
      "andamento" => "#{BADGE_BASE_CLASSES} bg-blue-50 text-blue-700 ring-blue-600/20",
      "sobrestado" => "#{BADGE_BASE_CLASSES} bg-yellow-50 text-yellow-700 ring-yellow-600/20",
      "gestao" => "#{BADGE_BASE_CLASSES} bg-green-50 text-green-700 ring-green-600/20"
    }
    classes[status] || "#{BADGE_BASE_CLASSES} bg-gray-50 text-gray-700 ring-gray-600/20"
  end

  def step_badge_class(step)
    badge_steps[step] || "#{BADGE_BASE_CLASSES} bg-gray-50 text-gray-700 ring-gray-600/20"
  end

  private

  def badge_steps
    {
      "indefinido" => "#{BADGE_BASE_CLASSES} bg-gray-50 text-gray-700 ring-gray-600/20",
      "planejamento_diligencia" => "#{BADGE_BASE_CLASSES} bg-yellow-50 text-yellow-700 ring-yellow-600/20",
      "apuracao_indice_reajuste" => "#{BADGE_BASE_CLASSES} bg-green-50 text-green-700 ring-green-600/20",
      "atesto_conveniencia_oportunidade" => "#{BADGE_BASE_CLASSES} bg-blue-50 text-blue-700 ring-blue-600/20",
      **badge_steps_extended
    }
  end

  def badge_steps_extended
    {
      "orcamento_mapa_estimativo" => "#{BADGE_BASE_CLASSES} bg-teal-50 text-teal-700 ring-teal-600/20",
      "relatorio_contratacao" => "#{BADGE_BASE_CLASSES} bg-indigo-50 text-indigo-700 ring-indigo-600/20",
      "disponibilidade_orcamentaria" => "#{BADGE_BASE_CLASSES} bg-green-50 text-green-700 ring-green-600/20",
      "minuta_edital" => "#{BADGE_BASE_CLASSES} bg-gray-50 text-gray-700 ring-gray-600/20",
      "parecer_autorizacao" => "#{BADGE_BASE_CLASSES} bg-gray-50 text-gray-700 ring-gray-600/20",
      "selecao_fornecedor" => "#{BADGE_BASE_CLASSES} bg-purple-50 text-purple-700 ring-purple-600/20",
      "emissao_empenho" => "#{BADGE_BASE_CLASSES} bg-green-50 text-green-700 ring-green-600/20",
      "assinatura_contrato" => "#{BADGE_BASE_CLASSES} bg-red-50 text-red-700 ring-red-600/10"
    }
  end
end
