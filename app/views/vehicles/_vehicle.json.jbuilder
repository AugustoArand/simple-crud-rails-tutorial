json.extract! vehicle, :id, :marca, :modelo, :ano, :cor, :placa, :kilometragem, :created_at, :updated_at
json.url vehicle_url(vehicle, format: :json)
