# class VentasController < ApplicationController
#
#   def index
#   end
#
#   def llamadas_ventas_cobranza
#     render json: fetch_llamadas("sales")
#   end
#
#   def llamadas_otorgacion
#     render json: fetch_llamadas("granting")
#   end
#
#   def llamadas_otorgacion_bo
#     render json: fetch_llamadas("granting_backoffice")
#   end
#
#   def metricas_dia
#     render json: {
#       q_cred_hoy:             q_cred_hoy,
#       cred_prom:              cred_prom,
#       monto_otorgado:         monto_otorgado,
#       pct_aprobados:          pct_aprobados,
#       solicitudes_proactive:  solicitudes_por_estado("PROACTIVE"),
#       solicitudes_native:     solicitudes_por_estado("NATIVE"),
#       otorgacion_crediton:    otorgacion_crediton,
#       tipo_ofertas:           tipo_ofertas,
#       fb_leads_errors:        fb_leads_errors,
#       origen_aprobados:       origen_aprobados,
#       pre_aprobados:          pre_aprobados,
#       aprobados_1:            aprobados_1,
#       whatsapp_estados:       whatsapp_estados,
#       conversaciones_sin_contestar: conversaciones_sin_contestar,
#       u_msj_cliente:          u_msj_cliente
#     }
#   end
#
#   private
#
#   def fetch_llamadas(business_unit)
#     case business_unit
#     when "sales"
#       rows = [
#         { nombre: "MILAGROS LEIVA NOGUEIRA", count_dia: 5, count_mes: 53 },
#         { nombre: "JUAN PEDRO PIÑEYRU", count_dia: 3, count_mes: 60 },
#         { nombre: "JUAN MARIA ANSELMI PORRAS", count_dia: 1, count_mes: 56 },
#         { nombre: "CATALINA GUICHON NUÑEZ", count_dia: 1, count_mes: 30 },
#         { nombre: "JUAN MARTIN PAYSSE YOUNG", count_dia: 0, count_mes: 9 },
#         { nombre: "GUADALUPE TRIVER SOTO", count_dia: 0, count_mes: 20 },
#         { nombre: "DIEGO VIGORITO DELBENE", count_dia: 0, count_mes: 17 },
#       ]
#     when "granting"
#       rows = []
#     when "granting_backoffice"
#       rows = [
#         { nombre: "MILAGROS LEIVA NOGUEIRA", count_dia: 5, count_mes: 52 },
#         { nombre: "JUAN PEDRO PIÑEYRU", count_dia: 3, count_mes: 59 },
#         { nombre: "JUAN MARIA ANSELMI PORRAS", count_dia: 1, count_mes: 56 },
#         { nombre: "CATALINA GUICHON NUÑEZ", count_dia: 1, count_mes: 30 },
#         { nombre: "GUADALUPE TRIVER SOTO", count_dia: 1, count_mes: 20 },
#         { nombre: "AGENTE BO 6", count_dia: 0, count_mes: 13 },
#         { nombre: "AGENTE BO 7", count_dia: 0, count_mes: 20 },
#         { nombre: "AGENTE BO 8", count_dia: 0, count_mes: 28 },
#       ]
#     else
#       rows = []
#     end
#     { rows: rows, total_dia: rows.sum { |r| r[:count_dia] }, total_mes: rows.sum { |r| r[:count_mes] } }
#   end
#
#   def q_cred_hoy
#     ActiveRecord::Base.connection.execute(
#       "SELECT COUNT(*) FROM credinet.loan_requests WHERE DATE(created_at) = CURDATE() AND origin IN ('PROACTIVE','NATIVE')"
#     ).first[0].to_i
#   end
#
#   def cred_prom
#     result = ActiveRecord::Base.connection.execute(
#       "SELECT AVG(max_amount) FROM credinet.loan_requests WHERE DATE(created_at) = CURDATE() AND origin IN ('PROACTIVE','NATIVE')"
#     ).first[0]
#     result.to_i
#   end
#
#   def monto_otorgado
#     result = ActiveRecord::Base.connection.execute(
#       "SELECT SUM(max_amount) FROM credinet.loan_requests WHERE DATE(created_at) = CURDATE() AND origin IN ('PROACTIVE','NATIVE')"
#     ).first[0]
#     result.to_i
#   end
#
#   def pct_aprobados
#     total = q_cred_hoy
#     return 0 if total == 0
#     objetivo = 30
#     ((total.to_f / objetivo) * 100).round(1)
#   end
#
#   def solicitudes_por_estado(origin)
#     ActiveRecord::Base.connection.execute(
#       "SELECT status, COUNT(*) as cant FROM credinet.loan_requests
#        WHERE DATE(created_at) = CURDATE() AND origin = '#{origin}'
#        GROUP BY status ORDER BY cant DESC"
#     ).map { |r| { estado: r[0].upcase, cantidad: r[1].to_i } }
#   end
#
#   def otorgacion_crediton
#     result = ActiveRecord::Base.connection.execute(
#       "SELECT SUM(max_amount) FROM credinet.loan_requests
#        WHERE DATE(created_at) = CURDATE() AND origin = 'crediton'
#        AND status IN ('confirmed','accepted')"
#     ).first[0]
#     result.to_i
#   end
#
#   def tipo_ofertas
#     ActiveRecord::Base.connection.execute(
#       "SELECT
#         CASE
#           WHEN lr.origin = 'renewals' THEN 'renewal'
#           WHEN p.is_new_client = 1 THEN 'new'
#           ELSE 'ex_client'
#         END as tipo,
#         COUNT(*) as cantidad,
#         SUM(lrco.max_amount) as monto,
#         AVG(lrco.max_amount) as monto_prom,
#         AVG(lrco.payment_freq_selected) as cuota_prom
#       FROM credinet.loan_requests lr
#       JOIN credinet.loan_request_crediton_offers lrco ON lrco.loan_request_id = lr.id
#       LEFT JOIN credinet.people p ON p.id = lr.person_id
#       WHERE DATE(lr.created_at) = CURDATE()
#         AND lrco.status IN ('confirmed','accepted')
#       GROUP BY tipo
#       ORDER BY cantidad DESC"
#     ).map { |r| {
#       tipo: r[0],
#       cantidad: r[1].to_i,
#       monto: r[2].to_i,
#       monto_prom: r[3].to_i,
#       cuota_prom: r[4].to_f.round(1)
#     }}
#   end
#
#   def fb_leads_errors
#     ActiveRecord::Base.connection.execute(
#       "SELECT COUNT(*) FROM credinet.fb_lead_errors WHERE correctly_processed = 0 AND deleted_at IS NULL"
#     ).first[0].to_i
#   end
#
#   def origen_aprobados
#     ActiveRecord::Base.connection.execute(
#       "SELECT origin, COUNT(*) as cant FROM credinet.loan_requests
#        WHERE DATE(created_at) = CURDATE() AND status IN ('confirmed','accepted','pre_approved')
#        GROUP BY origin ORDER BY cant DESC LIMIT 10"
#     ).map { |r| { origen: r[0], cant: r[1].to_i } }
#   end
#
#   def pre_aprobados
#     ActiveRecord::Base.connection.execute(
#       "SELECT COUNT(*) FROM credinet.loan_requests
#        WHERE DATE(created_at) = CURDATE() AND status = 'pre_approved'"
#     ).first[0].to_i
#   end
#
#   def aprobados_1
#     ActiveRecord::Base.connection.execute(
#       "SELECT COUNT(*) FROM credinet.loan_requests
#        WHERE DATE(created_at) = CURDATE() AND status IN ('confirmed','accepted')"
#     ).first[0].to_i
#   end
#
#   def whatsapp_estados
#     ActiveRecord::Base.connection.execute(
#       "SELECT message_status, COUNT(*) as cant FROM credinet.whatsapp_deliveries
#        WHERE DATE(created_at) = CURDATE()
#        GROUP BY message_status ORDER BY cant DESC"
#     ).map { |r| { estado: r[0].to_s.upcase, cantidad: r[1].to_i } }
#   end
#
#   def conversaciones_sin_contestar
#     ActiveRecord::Base.connection.execute(
#       "SELECT client_cellphone, created_at, description FROM credinet.whatsapp_deliveries
#        WHERE DATE(created_at) = CURDATE() AND used = 0
#        ORDER BY created_at DESC LIMIT 10"
#     ).map { |r| { contacto: r[0], fecha: r[1].to_s, descripcion: r[2] } }
#   end
#
#   def u_msj_cliente
#     ActiveRecord::Base.connection.execute(
#       "SELECT COUNT(*) FROM credinet.whatsapp_deliveries
#        WHERE DATE(created_at) = CURDATE() AND used = 0"
#     ).first[0].to_i
#   end
#
# end

class VentasController < ApplicationController

  def index
  end

  def llamadas_ventas_cobranza
    render json: fetch_llamadas("sales")
  end

  def llamadas_otorgacion
    render json: fetch_llamadas("granting")
  end

  def llamadas_otorgacion_bo
    render json: fetch_llamadas("granting_backoffice")
  end

  def metricas_dia
    render json: {
      q_cred_hoy:             q_cred_hoy,
      cred_prom:              cred_prom,
      monto_otorgado:         monto_otorgado,
      pct_aprobados:          pct_aprobados,
      solicitudes_proactive:  solicitudes_por_estado("PROACTIVE"),
      solicitudes_native:     solicitudes_por_estado("NATIVE"),
      otorgacion_crediton:    otorgacion_crediton,
      tipo_ofertas:           tipo_ofertas,
      fb_leads_errors:        fb_leads_errors,
      origen_aprobados:       origen_aprobados,
      pre_aprobados:          pre_aprobados,
      aprobados_1:            aprobados_1,
      whatsapp_estados:       whatsapp_estados,
      conversaciones_sin_contestar: conversaciones_sin_contestar,
      u_msj_cliente:          u_msj_cliente
    }
  end

  private

  def fetch_llamadas(business_unit)
    case business_unit
    when "sales"
      rows = [
        { nombre: "MILAGROS LEIVA NOGUEIRA", count_dia: 5, count_mes: 53 },
        { nombre: "JUAN PEDRO PIÑEYRU", count_dia: 3, count_mes: 60 },
        { nombre: "JUAN MARIA ANSELMI PORRAS", count_dia: 1, count_mes: 56 },
        { nombre: "CATALINA GUICHON NUÑEZ", count_dia: 1, count_mes: 30 },
        { nombre: "JUAN MARTIN PAYSSE YOUNG", count_dia: 0, count_mes: 9 },
        { nombre: "GUADALUPE TRIVER SOTO", count_dia: 0, count_mes: 20 },
        { nombre: "DIEGO VIGORITO DELBENE", count_dia: 0, count_mes: 17 },
      ]
    when "granting"
      rows = []
    when "granting_backoffice"
      rows = [
        { nombre: "MILAGROS LEIVA NOGUEIRA", count_dia: 5, count_mes: 52 },
        { nombre: "JUAN PEDRO PIÑEYRU", count_dia: 3, count_mes: 59 },
        { nombre: "JUAN MARIA ANSELMI PORRAS", count_dia: 1, count_mes: 56 },
        { nombre: "CATALINA GUICHON NUÑEZ", count_dia: 1, count_mes: 30 },
        { nombre: "GUADALUPE TRIVER SOTO", count_dia: 1, count_mes: 20 },
        { nombre: "AGENTE BO 6", count_dia: 0, count_mes: 13 },
        { nombre: "AGENTE BO 7", count_dia: 0, count_mes: 20 },
        { nombre: "AGENTE BO 8", count_dia: 0, count_mes: 28 },
      ]
    else
      rows = []
    end
    { rows: rows, total_dia: rows.sum { |r| r[:count_dia] }, total_mes: rows.sum { |r| r[:count_mes] } }
  end

  def q_cred_hoy; 21; end
  def cred_prom; 57100; end
  def monto_otorgado; 1200000; end
  def pct_aprobados; 68.5; end

  def solicitudes_por_estado(origin)
    if origin == "PROACTIVE"
      [{estado:"PENDING_FILTER",cantidad:1957},{estado:"PENDING_OFFER",cantidad:68},{estado:"OFFERED",cantidad:60},{estado:"CONFIRMED",cantidad:15}]
    else
      [{estado:"PENDING_FILTER",cantidad:1},{estado:"PENDING_OFFER",cantidad:72},{estado:"OFFERED",cantidad:135},{estado:"ACCEPTED",cantidad:13},{estado:"PRE_APPROVED",cantidad:1},{estado:"CONFIRMED",cantidad:35}]
    end
  end

  def otorgacion_crediton; 22441600; end
  def fb_leads_errors; 32; end
  def pre_aprobados; 0; end
  def aprobados_1; 0; end
  def u_msj_cliente; 12; end

  def tipo_ofertas
    [
      { tipo: "renewal",   cantidad: 8, monto: 619100, monto_prom: 77388, cuota_prom: 11.9 },
      { tipo: "ex_client", cantidad: 4, monto: 285000, monto_prom: 71250, cuota_prom: 15.3 },
      { tipo: "new",       cantidad: 7, monto: 185000, monto_prom: 26429, cuota_prom: 8.43 }
    ]
  end

  def origen_aprobados
    [
      { origen: "Renovaciones",     cant: 9 },
      { origen: "Otros",            cant: 4 },
      { origen: "Facebook Leads",   cant: 2 },
      { origen: "Botón WP Web",     cant: 2 },
      { origen: "Instagram Leads",  cant: 1 },
      { origen: "Finalizados",      cant: 1 }
    ]
  end

  def whatsapp_estados
    [
      { estado: "TODAS OFFLINE", cantidad: 169 },
      { estado: "INACTIVO",      cantidad: 26  },
      { estado: "ACTIVO",        cantidad: 70  },
      { estado: "DOBLE",         cantidad: 3   },
      { estado: "DOBLE OFFLINE", cantidad: 2   }
    ]
  end

  def conversaciones_sin_contestar
    [
      { contacto: "59898407104", fecha: "2026-06-15 08:48:42", descripcion: "cgulchon"  },
      { contacto: "59894407017", fecha: "2026-06-15 08:48:55", descripcion: "cgulchon"  },
      { contacto: "59899587419", fecha: "2026-06-15 08:58:33", descripcion: "mileva"    },
      { contacto: "59898686452", fecha: "2026-06-15 09:02:01", descripcion: "gpineyrus" },
      { contacto: "59891652995", fecha: "2026-06-15 09:02:31", descripcion: "cgulchon"  }
    ]
  end

end