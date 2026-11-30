setwd("C:\Users\dgarc\OneDrive\Documentos\02 Formación\03 UNED\Asignaturas\13 TFM\Análisis longitudinal de la pobreza en España\Microdatos\LONGITUDINALES\ficheros INE\Ficheros H")

# ---------------------------------------------------------
# Objetivo:
# Crear el dataframe de trabajo base uniendo los ficheros de los Hogares
# 1. Cargar todas las ECV y combinarlas identificando la encuesta de la que parte cada registro
# 2. Eliminar registros duplicados por concatenado ID-Año
# 3. Mostrar conteo de datos por encuesta antes y después de eliminar duplicados
# 4. Exportar el dataframe final como CSV y el resumen de cargas

# Observaciones:
# Los datos de las ECV deben tomarse como CSV separados por comas
#
# Autor: David García Martínez
# ---------------------------------------------------------

# =======================
# CONFIGURACIÓN INICIAL |
# =======================
primera_encuesta <- 8


# ---------------------------------------------------------
# LIMPIAR ENTORNO ANTES DE COMENZAR
# ---------------------------------------------------------
rm(
  list = setdiff(
    ls(),
    c("primera_encuesta")
  )
)
gc()

# ---------------------------------------------------------
# CARGAR ENCUESTAS EN CSV (ECV 2008-11 a ECV2018-21)
# ---------------------------------------------------------

# Obtener la lista de archivos CSV del directorio actual
lista_csv <- list.files(
  pattern = "\\.csv$",
  ignore.case = TRUE
)

for(i in seq_along(lista_csv)){
  # Importar CSV
  archivo_actual <- lista_csv[i]
  NuevosDatos <-read.csv(archivo_actual)
  
  # Contar y sumar registros
  cat(
    "Archivo:",archivo_actual,
    "- Registros: ", nrow(NuevosDatos),
    "\n"
  )
  
  # Crear código ECV
  num_ecv <-paste0(
    "ECV",
    sprintf("%02d",primera_encuesta+i-1),
    "-",
    sprintf("%02d",primera_encuesta+i+3-1)
  )
  
  # Añadir columnas de interés
  NuevosDatos$NumECV <- num_ecv # Añadir Número de ECV
  
  # Si es el primer fichero, crear dataframe
  # Si no es el primero, combinar con el dataframe
  
  if (i == 1) {
    CDatosH_L <- NuevosDatos  # Crear el dataframe acumulador
    
  } else {# Combinar con los datos ya existentes
    CDatosH_L <- merge( 
      CDatosH_L,
      NuevosDatos,
      all = TRUE
    )
  }
}

# ---------------------------------------------------------
# REORDENAR COLUMNAS
# ---------------------------------------------------------
CDatosH_L <- CDatosH_L[,
  c("NumECV",
    setdiff(names(CDatosH_L),"NumECV")
  )
]

# ---------------------------------------------------------
# RECUENTO DE DATOS POR ENCUESTA
# ---------------------------------------------------------
resumen_numecv <- as.data.frame(table(CDatosH_L$NumECV))

names(resumen_numecv) <- c(
  "NumECV",
  "Frecuencia_Inicial"
)

# ---------------------------------------------------------
# ELIMINAR DUPLICADOS POR CONCATENADO ID-AÑO
# ---------------------------------------------------------

# Añadir concatenado ID-AÑO
CDatosH_L$Conc_ID_Ano <- gsub(" ","",paste(CDatosH_L$HB010,CDatosH_L$HB030))

# Eliminar duplicados
CDatosH_L <- CDatosH_L[order(CDatosH_L$NumECV), ] # Ordenar de más antiguo a más nuevo
CDatosH_L <- subset(CDatosH_L,!duplicated(Conc_ID_Ano, fromLast=TRUE))

# Eliminar columna concatenado
CDatosH_L$Conc_ID_Ano <- NULL

# ---------------------------------------------------------
#RECUENTO DE DATOS POR ENCUESTA FINAL
# ---------------------------------------------------------

resumen_numecv2 <- as.data.frame(table(CDatosH_L$NumECV))
resumen_numecv$Frecuencia_Final <- resumen_numecv2$Freq
resumen_numecv$Duplicados_Eliminados <-
  resumen_numecv$Frecuencia_Inicial - resumen_numecv$Frecuencia_Final

print(resumen_numecv)

# ---------------------------------------------------------
# EXPORTAR RESULTADOS FINALES
# ---------------------------------------------------------

# Crear carpeta de resultados si no existe

if (!dir.exists("Resultados")) {
  dir.create("Resultados")
}

# Exportar dataframe completo
write.csv2(
  CDatosH_L,
  file = file.path("Resultados", "CDatosH_L.csv"),
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

# Exportar resumen de carga de ficheros
write.table(
  resumen_numecv,
  file = file.path("Resultados","Resumen Carga ficheros H.csv"),
  sep="\t",
  row.names = FALSE,
  quote=FALSE,
  fileEncoding = "UTF-8"
)

# ---------------------------------------------------------
# LIBERAR MEMORIA ELIMINANDO OBJETOS AUXILIARES
# ---------------------------------------------------------
rm(
  list = setdiff(
    ls(),
    c("CDatosH_L", "resumen_numecv")
  )
)

gc() # Solicitar a R la liberación de memoria no utilizada


# ---------------------------------------------------------
# MENSAJE DE CONFIRMACIÓN
# ---------------------------------------------------------
cat(
  "\nExportación finalizada correctamente.\n",
  "Archivo generado: CDatosH_L.csv\n",
  "Archivo generado: Resumen Carga ficheros H.csv\n"
)