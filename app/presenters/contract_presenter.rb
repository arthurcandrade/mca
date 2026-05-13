# frozen_string_literal: true

class ContractPresenter
  attr_reader :contract

  def initialize(contract)
    @contract = contract
  end

  def initial_value
    contract.base_contract&.total_value || contract.total_value
  end

  def current_value
    Money.new(Contract.where(base_contract_id: contract.base_contract_id).sum(:total_value_cents), "BRL")
  end

  def accumulated_paid_value
    cents = InvoiceCommitmentNote
            .joins(invoice: { payment: :contract })
            .where(contracts: { base_contract_id: contract.base_contract_id })
            .sum(:used_value_cents)
    Money.new(cents, "BRL")
  end

  def current_paid_value
    contract.paid_value
  end

  def current_balance
    contract.total_value - current_paid_value
  end

  def available_balance
    total_commited_cents = contract.commitment_notes.sum(:commited_value_cents)
    total_reserved_cents = InvoiceCommitmentNote
                           .joins(:commitment_note)
                           .where(commitment_notes: { contract_id: contract.id })
                           .sum(:used_value_cents)

    total_remaining_cents = total_commited_cents - total_reserved_cents
    available_balance_cents = current_balance.cents - total_remaining_cents

    Money.new(available_balance_cents, "BRL")
  end

  def current_execution_percentage
    return 0.0 if contract.total_value_cents.zero?

    (current_paid_value.cents.to_f / contract.total_value_cents * 100).round(1)
  end

  def global_execution_percentage
    return 0.0 if current_value.cents.zero?

    (accumulated_paid_value.cents.to_f / current_value.cents * 100).round(1)
  end
end
