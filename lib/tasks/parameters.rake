require_relative "../cli_progress_bar"

namespace :parameters do
  # bundle exec rake parameters:seed
  desc "Seed all base system parameters (Job Titles, Roles, Departments, Resource Types, Contract Types)"
  task seed: :environment do
    def seed_model(model_class, entries, title)
      total = entries.size
      existing_names = []

      entries.each_with_index do |name, index|
        record = model_class.new(name: name, active: true)

        unless record.save
          if record.errors.details[:name].any? { |error_detail| error_detail[:error] == :taken }
            existing_names << name
          end
        end
        CliProgressBar.print_progress(index + 1, total, title)
      end

      if existing_names.any?
        puts "-> Os seguintes registros já existiam e foram ignorados: #{existing_names.join(', ')}\n\n"
      else
        puts "-> Todos os registros foram inseridos som sucesso.\n\n"
      end
    end

    puts "====================================================================="
    puts "Iniciando a inserção automática de Parâmetros do Sistema"
    puts "=====================================================================\n\n"

    job_titles = [
      "Diretor-Geral",
      "Diretor de Recursos Humanos",
      "Diretor Financeiro e Orçamentário",
      "Diretor de Tecnologia da Informação",
      "Diretor de Comunicação",
      "Coordenador",
      "Analista",
      "Gerente",
      "Técnico"
    ]
    seed_model(JobTitle, job_titles, "Cargos")

    roles = [
      "Gestor do Contrato",
      "Fiscal do Contrato",
      "Preposto do Contrato",
      "Equipe Técnica ou Operacional",
      "Autoridade Competente",
      "Auditor ou Controlador"
    ]
    seed_model(ContractManagementRole, roles, "Papéis na Gestão")

    resources = [
      "Custeio",
      "Investimento"
    ]
    seed_model(FinancialResourceType, resources, "Recursos Financeiros")

    departments = [
      "CITEC",
      "NT",
      "CSTI",
      "DSTI",
      "Externo"
    ]
    seed_model(Department, departments, "Departamentos")

    contract_types = [
      "Edital",
      "Inexigibilidade",
      "Adesão à Ata de Registro de Preço (Interno)",
      "Adesão à Ata de Registro de Preço (Externo)"
    ]
    seed_model(ContractType, contract_types, "Tipos de Contratação")

    puts "====================================================================="
    puts "Operação finalizada!"
    puts "====================================================================="
  end
end
