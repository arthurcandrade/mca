# frozen_string_literal: true

# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

{
  "Analista" => "analyst",
  "Gestor" => "manager",
  "Administrador" => "admin"
}.each do |name, slug|
  Role.find_or_create_by!(name: name) do |role|
    role.slug = slug
  end
end

User.find_or_create_by!(
  name: "Administrador",
  email: "admin@admin.com",
  registration: "00000000000"
) do |record|
  record.password = "password"
  record.password_confirmation = "password"
  record.save!
  Assignment.create!(user: record, role: Role.find_by(slug: "admin"))
end

[
  "Diretor-Geral",
  "Diretor de Recursos Humanos",
  "Diretor Financeiro e Orçamentário",
  "Diretor de Tecnologia da Informação",
  "Diretor de Comunicação",
  "Coordenador",
  "Analista",
  "Gerente",
  "Técnico"
].each do |name|
  JobTitle.find_or_create_by!(name: name) do |record|
    record.active = true
  end
end

[
  "Gestor do Contrato",
  "Fiscal do Contrato",
  "Preposto do Contrato",
  "Equipe Técnica ou Operacional",
  "Autoridade Competente",
  "Auditor ou Controlador"
].each do |name|
  ContractManagementRole.find_or_create_by!(name: name) do |record|
    record.active = true
  end
end

%w[
  Custeio
  Investimento
].each do |name|
  FinancialResourceType.find_or_create_by!(name: name) do |record|
    record.active = true
  end
end

%w[
  CITEC
  NT
  CSTI
  DSTI
  Externo
].each do |name|
  Department.find_or_create_by!(name: name) do |record|
    record.active = true
  end
end

[
  "Edital",
  "Inexigibilidade",
  "Adesão à Ata de Registro de Preço (Interno)",
  "Adesão à Ata de Registro de Preço (Externo)"
].each do |name|
  ContractType.find_or_create_by!(name: name) do |record|
    record.active = true
  end
end
