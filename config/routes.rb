Rails.application.routes.draw do
  root 'ventas#index'

  get 'ventas/index'
  get 'ventas/llamadas_ventas_cobranza', to: 'ventas#llamadas_ventas_cobranza'
  get 'ventas/llamadas_otorgacion',      to: 'ventas#llamadas_otorgacion'
  get 'ventas/llamadas_otorgacion_bo',   to: 'ventas#llamadas_otorgacion_bo'
  get 'ventas/metricas_dia',             to: 'ventas#metricas_dia'
end