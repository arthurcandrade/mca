# frozen_string_literal: true

class DashboardPresenter
  def initialize(user)
    @user = user
  end

  def pca_completion_percentage
    contract_plans = ContractPlan.where("pca_year::integer = ?", Date.current.year)
    total = contract_plans.count
    return 0.0 if total.zero?

    completed = contract_plans.where(status: %i[gestao arquivo]).count
    ((completed.to_f / total) * 100).round(1)
  end

  def active_contracts_count
    Contract.in_execution.count
  end

  def total_committed
    cents = CommitmentNote.in_execution.sum(:commited_value_cents)
    Money.new(cents, "BRL")
  end

  def total_paid
    cents = InvoiceCommitmentNote
            .joins(invoice: { payment: :contract })
            .merge(Contract.in_execution)
            .sum(:used_value_cents)
    Money.new(cents, "BRL")
  end

  def total_available
    total_committed - total_paid
  end
end
