class Vehicle
  include Mongoid::Document
  include Mongoid::Timestamps

  # Campos do documento
  field :marca, type: String
  field :modelo, type: String
  field :ano, type: Integer
  field :cor, type: String
  field :placa, type: String
  field :kilometragem, type: BigDecimal

  # Validações
  validates :marca, presence: { message: "deve ser preenchida" }
  validates :modelo, presence: { message: "deve ser preenchido" }
  validates :ano, presence: { message: "deve ser preenchido" }, 
                  numericality: { only_integer: true, greater_than: 1900, less_than_or_equal_to: -> { Time.current.year + 1 } }
  validates :cor, presence: { message: "deve ser preenchida" }
  validates :placa, presence: { message: "deve ser preenchida" }, 
                    uniqueness: { message: "já está cadastrada" },
                    format: { with: /\A[A-Z]{3}-?[0-9]{4}\z/, message: "deve estar no formato ABC-1234" }
  validates :kilometragem, presence: { message: "deve ser preenchida" }, 
                           numericality: { greater_than_or_equal_to: 0, message: "deve ser maior ou igual a zero" }

  # Callbacks
  before_validation :normalize_placa

  # Índices para melhor performance
  index({ placa: 1 }, { unique: true })
  index({ marca: 1, modelo: 1 })

  private

  def normalize_placa
    self.placa = placa.upcase.gsub(/[^A-Z0-9]/, '') if placa.present?
  end
end
