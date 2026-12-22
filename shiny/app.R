library(shiny)
library(tidyverse)
library(stringr)

SPEC_LOADER_PATH <- if (file.exists(file.path("R", "load_spec.R"))) {
  file.path("R", "load_spec.R")
} else {
  file.path("..", "R", "load_spec.R")
}
source(SPEC_LOADER_PATH)
BII_SPEC <- read_bii_spec()
BII_ROOT <- BII_SPEC$root

# ============================================================
# BII – nomenclatura (UI: nomi estesi + abbreviazioni)
# Grafici: SOLO abbreviazioni
# Bande nei grafici: stessi colori dei box
# ============================================================

SUBTEST_INFO <- spec_subtest_table(BII_SPEC) %>%
  transmute(
    abbr = id,
    label = paste0(name, " (", id, ")"),
    max_raw = raw_max
  )
SUBTESTS_ALL <- SUBTEST_INFO$abbr
QI_TOTALE_TASKS <- BII_SPEC$battery$quotients$QI_totale$components
QI_RAPIDO_TASKS <- BII_SPEC$battery$quotients$QI_rapido$components
INDEX_IDS <- names(BII_SPEC$battery$indices)
INDICES_SPEC <- c(
  lapply(BII_SPEC$battery$indices, function(x) x$modes$complete),
  list(QI_rapido = QI_RAPIDO_TASKS, QI_totale = QI_TOTALE_TASKS)
)
INDEX_LABELS <- c(
  setNames(
    vapply(BII_SPEC$battery$indices, function(x) paste0(x$name, " (", x$domain, ")"), character(1)),
    INDEX_IDS
  ),
  QI_rapido = paste0(BII_SPEC$battery$quotients$QI_rapido$name, " (", length(QI_RAPIDO_TASKS), " subtest)"),
  QI_totale = paste0(BII_SPEC$battery$quotients$QI_totale$name, " (", length(QI_TOTALE_TASKS), " subtest)")
)
INDEX_ABBR_PLOT <- c(
  setNames(INDEX_IDS, INDEX_IDS),
  QI_rapido = "QI rap",
  QI_totale = "QI tot"
)

# ============================================================
# Colori (coerenti: box + bande grafici)
# ============================================================

# Gli stessi colori di manual/stile.typ e sito/stile.scss.
VERDE <- "#0b5c55"; SABBIA <- "#dcbb90"; CREMA <- "#f8f3ea"
CARATTERE <- c("Segoe UI", "Helvetica Neue", "Arial", "Liberation Sans", "sans-serif")

# Dal sabbia al verde: livelli di un continuo, non semafori.
COLORS_LEVELS <- c(
  "Molto basso" = "#b9813f",
  "Basso"       = "#dcbb90",
  "Nella norma" = "#e6f0ee",
  "Alto"        = "#8fc1ba",
  "Molto alto"  = "#3c8a81",
  "Non calcolato" = "#bdbdbd"
)

theme_bii <- function(size) theme_minimal(base_size = size, base_family = if (.Platform$OS.type == "windows") "Segoe UI" else "") +
  theme(axis.title = element_text(colour = "grey35"), panel.grid.minor = element_blank())

BII_THEME <- bslib::bs_theme(version = 5, primary = VERDE, fg = "#222222", bg = "#ffffff", base_font = CARATTERE, heading_font = CARATTERE, "headings-color" = VERDE, "border-radius" = "3px")
BII_CSS <- sprintf("
  .testata { background: %1$s; color: #fff; padding: 14px 20px; margin: 0 -12px 14px; }
  .testata b { font-size: 1.7rem; margin-right: .5rem; }
  .avviso { background: %3$s; border-left: 5px solid %1$s; padding: 10px 14px; margin-bottom: 14px; }
  .well { background: %3$s; border: 1px solid %2$s; }
  h3 { font-size: 1.15rem; border-bottom: 1px solid %2$s; padding-bottom: 4px; margin-top: 1.2rem; }
  h4 { font-size: 1rem; }
  hr { border-color: %2$s; opacity: 1; }
  .indice { border-left: 8px solid; background: #fafafa; padding: 8px 14px; margin-bottom: 8px; }
  .indice p { margin: 0; }
  .indice .valore { font-size: 1.35rem; font-weight: 700; color: %1$s; }
  table th { color: %1$s; background: #e6f0ee !important; }", VERDE, SABBIA, CREMA)

# ============================================================
# NORME SIMULATE (norms_BII/)
# ============================================================

task_norms <- readr::read_csv(file.path(BII_ROOT, "norms_BII", "norme_subtest_SIMULATE.csv"), show_col_types = FALSE)
indices_norms <- readr::read_csv(file.path(BII_ROOT, "norms_BII", "norme_indici_SIMULATE.csv"), show_col_types = FALSE)

AGE_MIN_M <- min(task_norms$age_lo_m, na.rm = TRUE)
AGE_MAX_M <- max(task_norms$age_hi_m, na.rm = TRUE)

# ============================================================
# Campione standardizzazione (per “pesca casuale”)
# ============================================================

std_sample_raw <- readr::read_csv(file.path(BII_ROOT, "norms_BII", "campione_grezzi_SIMULATO.csv"), show_col_types = FALSE)

# ============================================================
# Utility
# ============================================================

fmt_blank <- function(x) ifelse(is.na(x), "", as.character(x))

age_group_from_months <- function(age_m, groups = BII_SPEC$battery$norming$index_age_groups) {
  hits <- vapply(groups, function(group) age_m >= group$min_months && age_m <= group$max_months, logical(1))
  if (!any(hits)) return(NA_character_)
  groups[[which(hits)[1]]]$id
}

age_band_from_months <- function(age_m, norms_tbl) {
  hit <- norms_tbl %>%
    distinct(age_band, age_lo_m, age_hi_m) %>%
    filter(age_lo_m <= age_m, age_hi_m >= age_m) %>%
    slice(1)
  if (nrow(hit) == 0) return(NA_character_)
  hit$age_band[[1]]
}

lookup_PP <- function(task, age_band, grezzo, norms_tbl) {
  if (is.na(grezzo) || is.na(age_band)) return(NA_real_)
  hit <- norms_tbl %>%
    filter(.data$task == !!task, .data$age_band == !!age_band, .data$grezzo == !!as.integer(grezzo)) %>%
    slice(1)
  if (nrow(hit) == 0) return(NA_real_)
  hit$PP[[1]]
}

lookup_SS <- function(indice, age_group, sommaPP, norms_tbl) {
  if (is.na(sommaPP) || is.na(age_group)) return(NA_real_)
  hit <- norms_tbl %>%
    filter(.data$indice == !!indice, .data$age_group == !!age_group, .data$sommaPP == !!as.integer(sommaPP)) %>%
    slice(1)
  if (nrow(hit) == 0) return(NA_real_)
  hit$SS[[1]]
}

# Intervallo di confidenza al 95% e percentile, letti dalla stessa tabella.
lookup_index_row <- function(indice, age_group, sommaPP, norms_tbl) {
  norms_tbl %>% filter(.data$indice == !!indice, .data$age_group == !!age_group, .data$sommaPP == !!as.integer(sommaPP)) %>% slice(1)
}

make_radar_df <- function(labels, values) {
  df <- tibble(
    axis = factor(labels, levels = labels),
    value = as.numeric(values),
    miss = is.na(value)
  )
  df %>%
    mutate(seg = cumsum(miss | lag(miss, default = TRUE))) %>%
    filter(!miss)
}

active_index_ids <- function(res) {
  c(
    if (isTRUE(res$compute_totale)) "QI_totale" else if (isTRUE(res$compute_rapido)) "QI_rapido" else NA_character_,
    INDEX_IDS
  ) |> stats::na.omit() |> as.character()
}

class_ss <- function(ss) {
  if (is.na(ss)) return(list(label = "Indice non calcolato", color = COLORS_LEVELS[["Non calcolato"]]))
  if (ss < 70)   return(list(label = "Molto basso", color = COLORS_LEVELS[["Molto basso"]]))
  if (ss < 85)   return(list(label = "Basso",       color = COLORS_LEVELS[["Basso"]]))
  if (ss <= 115) return(list(label = "Nella norma", color = COLORS_LEVELS[["Nella norma"]]))
  if (ss < 130)  return(list(label = "Alto",        color = COLORS_LEVELS[["Alto"]]))
  list(label = "Molto alto", color = COLORS_LEVELS[["Molto alto"]])
}

# ============================================================
# UI
# ============================================================

ui <- fluidPage(
  theme = BII_THEME, tags$head(tags$style(HTML(BII_CSS)), tags$script(HTML("$(function() { Shiny.addCustomMessageHandler('calcola', function(x) { setTimeout(function() { $('#compute').click(); }, 500); }); });"))), title = "BII – Profilo",
  div(class = "testata", tags$b("BII"), "Dal grezzo al profilo"),
  div(class = "avviso",
      "Batteria inventata a scopo didattico: norme simulate, nessun uso clinico o diagnostico. ",
      "Il QI totale è la misura più attendibile; gli indici si leggono con molta cautela."),
  sidebarLayout(
    sidebarPanel(
      h4("Età"),
      fluidRow(
        column(6, numericInput("age_y", "Anni", value = 10, min = AGE_MIN_M %/% 12, max = AGE_MAX_M %/% 12, step = 1)),
        column(6, numericInput("age_mo", "Mesi", value = 0, min = 0, max = 11, step = 1))
      ),
      tags$hr(),
      checkboxInput("prefer_rapido", "Preferisci QI rapido anche se QI totale è calcolabile", value = FALSE),
      tags$hr(),
      actionButton("random_subject", "Pesca 1 soggetto casuale (campione)"),
      tags$hr(),
      h4("Punteggi grezzi"),
      uiOutput("subtest_inputs"),
      tags$hr(),
      actionButton("compute", "Calcola", class = "btn-primary")
    ),
    mainPanel(
      uiOutput("warnings"),
      tags$hr(),
      
      h3("Subtest (PP, M = 10, DS = 3)"),
      plotOutput("subtests_plot", height = 520),
      
      tags$hr(),
      fluidRow(
        column(8, h3("Indici e quozienti (SS, M = 100, DS = 15)")),
        column(4, checkboxInput("show_radar_indices", "Mostra come radar", value = FALSE))
      ),
      conditionalPanel(
        condition = "input.show_radar_indices == false",
        plotOutput("indices_plot", height = 520)
      ),
      conditionalPanel(
        condition = "input.show_radar_indices == true",
        plotOutput("indices_radar", height = 560)
      ),
      
      tags$hr(),
      h3("Riepilogo indici"),
      uiOutput("index_boxes"),
      
      tags$hr(),
      h3("Tabella punteggi"),
      tableOutput("scores_table")
    )
  )
)

# ============================================================
# SERVER
# ============================================================

server <- function(input, output, session) {
  
  output$subtest_inputs <- renderUI({
    tagList(lapply(seq_len(nrow(SUBTEST_INFO)), function(i) {
      ab <- SUBTEST_INFO$abbr[i]
      lab <- SUBTEST_INFO$label[i]
      mx <- SUBTEST_INFO$max_raw[i]
      selectInput(
        inputId = paste0("raw_", ab),
        label = lab,
        choices = c("no dato" = "", setNames(as.character(0:mx), as.character(0:mx))),
        selected = ""
      )
    }))
  })
  
  observeEvent(list(input$age_y, input$age_mo), {
    y <- suppressWarnings(as.integer(input$age_y))
    mo <- suppressWarnings(as.integer(input$age_mo))
    if (is.na(y)) y <- AGE_MIN_M %/% 12
    if (is.na(mo)) mo <- 0L
    
    y_min <- AGE_MIN_M %/% 12
    y_max <- AGE_MAX_M %/% 12
    
    y <- max(y_min, min(y_max, y))
    max_mo <- if (y == y_max) (AGE_MAX_M %% 12) else 11
    min_mo <- if (y == y_min) (AGE_MIN_M %% 12) else 0
    
    mo <- max(min_mo, min(max_mo, mo))
    
    if (!identical(y, as.integer(input$age_y))) updateNumericInput(session, "age_y", value = y)
    if (!identical(mo, as.integer(input$age_mo))) updateNumericInput(session, "age_mo", value = mo, min = min_mo, max = max_mo)
  }, ignoreInit = TRUE)
  
  observeEvent(input$random_subject, {
    if (is.null(std_sample_raw) || nrow(std_sample_raw) == 0) {
      showNotification("Campione di standardizzazione non disponibile.", type = "error")
      return()
    }
    
    row <- std_sample_raw %>% slice_sample(n = 1)
    
    if ("age_y" %in% names(row)) {
      ay <- suppressWarnings(as.numeric(row$age_y[[1]]))
      if (is.finite(ay)) {
        
        yy <- floor(ay)
        mm <- round((ay - yy) * 12)
        
        if (mm >= 12) { yy <- yy + 1; mm <- 0 }
        if (mm < 0)   { mm <- 0 }
        
        y_min <- AGE_MIN_M %/% 12
        y_max <- AGE_MAX_M %/% 12
        
        yy <- max(y_min, min(y_max, yy))
        max_mo <- if (yy == y_max) (AGE_MAX_M %% 12) else 11
        min_mo <- if (yy == y_min) (AGE_MIN_M %% 12) else 0
        
        mm <- max(min_mo, min(max_mo, mm))
        
        updateNumericInput(session, "age_y", value = yy)
        updateNumericInput(session, "age_mo", value = mm, min = min_mo, max = max_mo)
      }
    }
    
    for (ab in SUBTESTS_ALL) {
      col <- paste0(ab, "_grezzo")
      if (col %in% names(row)) {
        vv <- row[[col]][[1]]
        if (is.na(vv)) {
          updateSelectInput(session, paste0("raw_", ab), selected = "")
        } else {
          updateSelectInput(session, paste0("raw_", ab), selected = as.character(as.integer(vv)))
        }
      } else {
        updateSelectInput(session, paste0("raw_", ab), selected = "")
      }
    }
    
    # Il calcolo parte quando il browser ha gia ricevuto i nuovi valori: qui
    # input$raw_* contiene ancora quelli vecchi.
    session$onFlushed(function() session$sendCustomMessage("calcola", TRUE))
  })
  
  results <- eventReactive(input$compute, {
    y <- suppressWarnings(as.integer(isolate(input$age_y)))
    mo <- suppressWarnings(as.integer(isolate(input$age_mo)))
    if (is.na(y) || is.na(mo)) return(list(ok = FALSE, msgs = c("Età non valida.")))
    
    age_m <- y * 12 + mo
    if (age_m < AGE_MIN_M || age_m > AGE_MAX_M) return(list(ok = FALSE, msgs = c("Età fuori range norme.")))
    
    age_band <- age_band_from_months(age_m, task_norms)
    age_group <- age_group_from_months(age_m)
    
    raw <- setNames(rep(NA_real_, nrow(SUBTEST_INFO)), SUBTEST_INFO$abbr)
    for (ab in SUBTEST_INFO$abbr) {
      vv <- isolate(input[[paste0("raw_", ab)]])
      raw[[ab]] <- suppressWarnings(ifelse(vv == "" || is.null(vv), NA_real_, as.numeric(vv)))
    }
    
    PP <- setNames(rep(NA_real_, length(raw)), names(raw))
    for (ab in names(raw)) {
      PP[[ab]] <- lookup_PP(task = ab, age_band = age_band, grezzo = raw[[ab]], norms_tbl = task_norms)
    }
    
    prefer_rapido <- isTRUE(isolate(input$prefer_rapido))
    have_totale <- all(!is.na(PP[QI_TOTALE_TASKS]))
    have_rapido <- all(!is.na(PP[QI_RAPIDO_TASKS]))
    
    compute_totale <- have_totale && !prefer_rapido
    compute_rapido <- if (prefer_rapido) have_rapido else (!have_totale && have_rapido)
    
    sumpp_totale <- if (compute_totale) sum(PP[QI_TOTALE_TASKS]) else NA_real_
    ss_totale <- if (compute_totale) lookup_SS("QI_totale", age_group, sumpp_totale, indices_norms) else NA_real_
    
    sumpp_rapido <- if (compute_rapido) sum(PP[QI_RAPIDO_TASKS]) else NA_real_
    ss_rapido <- if (compute_rapido) lookup_SS("QI_rapido", age_group, sumpp_rapido, indices_norms) else NA_real_
    
    ind_sumpp <- list(); ind_ss <- list()
    for (nm in INDEX_IDS) {
      req_tasks <- INDICES_SPEC[[nm]]
      ok <- all(!is.na(PP[req_tasks]))
      ind_sumpp[[nm]] <- if (ok) sum(PP[req_tasks]) else NA_real_
      ind_ss[[nm]] <- if (ok) lookup_SS(nm, age_group, ind_sumpp[[nm]], indices_norms) else NA_real_
    }
    
    msgs <- character(0)
    if (is.na(age_band) || is.na(age_group)) msgs <- c(msgs, "Età non classificabile (banda/gruppo).")
    if (!is.na(raw[["MP"]]) && is.na(PP[["MP"]])) msgs <- c(msgs, "MP si somministra solo da 9;0 anni: il punteggio non viene convertito.")
    if (!have_totale && !have_rapido) msgs <- c(msgs, "QI non calcolabile: mancano PP necessari per QI totale e QI rapido.")
    if (have_totale && prefer_rapido && !have_rapido) msgs <- c(msgs, "Preferenza QI rapido attiva, ma QI rapido non è calcolabile, nessun QI riportato.")
    
    list(
      ok = TRUE, msgs = msgs,
      age_m = age_m, age_band = age_band, age_group = age_group,
      raw = raw, PP = PP,
      compute_totale = compute_totale, compute_rapido = compute_rapido,
      sumpp_totale = sumpp_totale, ss_totale = ss_totale,
      sumpp_rapido = sumpp_rapido, ss_rapido = ss_rapido,
      ind_sumpp = ind_sumpp, ind_ss = ind_ss
    )
  })
  
  output$warnings <- renderUI({
    res <- results()
    if (!is.list(res)) return(NULL)
    if (!isTRUE(res$ok)) return(div(style="color:#8a5a1f; font-weight:600;", HTML("&#9888; Errore di input.")))
    if (length(res$msgs) == 0) return(NULL)
    div(lapply(res$msgs, function(m) div(style="color:#8a5a1f; font-weight:600;", HTML(paste0("&#9888; ", m)))))
  })
  
  # ============================================================
  # SUBTEST plot – bande con colori dei box
  # ============================================================
  output$subtests_plot <- renderPlot({
    res <- results(); req(isTRUE(res$ok))
    
    df <- tibble(
      abbr = factor(SUBTEST_INFO$abbr, levels = SUBTEST_INFO$abbr),
      PP = as.numeric(res$PP[SUBTEST_INFO$abbr])
    )
    
    bands <- tibble::tribble(
      ~ymin, ~ymax, ~band,
      1,     3.5,   "Molto basso",
      3.5,   6.5,   "Basso",
      6.5,   13.5,  "Nella norma",
      13.5,  16.5,  "Alto",
      16.5,  19,    "Molto alto"
    )
    
    ggplot() +
      geom_rect(data = bands,
                aes(xmin = -Inf, xmax = Inf, ymin = ymin, ymax = ymax, fill = band),
                alpha = 0.45, inherit.aes = FALSE) +
      scale_fill_manual(values = COLORS_LEVELS) +
      geom_hline(yintercept = c(3.5, 6.5, 13.5, 16.5), linewidth = 0.3, alpha = 0.35) +
      geom_point(data = df %>% filter(!is.na(PP)), aes(x = abbr, y = PP), size = 3.4, colour = VERDE) +
      geom_line(data = df %>% filter(!is.na(PP)), aes(x = abbr, y = PP, group = 1), linewidth = 0.7, colour = VERDE) +
      scale_y_continuous(limits = c(1, 19), breaks = 1:19) +
      labs(x = NULL, y = "Punteggio ponderato (PP)") +
      guides(fill = "none") +
      theme_bii(14) +
      theme(panel.grid.major.x = element_blank())
  })
  
  # ============================================================
  # INDICI plot – bande con colori dei box
  # ============================================================
  output$indices_plot <- renderPlot({
    res <- results(); req(isTRUE(res$ok))
    
    idx_names <- active_index_ids(res)
    
    SS_vals <- sapply(idx_names, function(nm) {
      if (nm == "QI_totale") return(res$ss_totale)
      if (nm == "QI_rapido") return(res$ss_rapido)
      res$ind_ss[[nm]]
    })
    
    df <- tibble(
      abbr = factor(unname(INDEX_ABBR_PLOT[idx_names]), levels = unname(INDEX_ABBR_PLOT[idx_names])),
      SS = as.numeric(SS_vals)
    )
    
    bands <- tibble::tribble(
      ~ymin, ~ymax, ~band,
      40,  70,  "Molto basso",
      70,  85,  "Basso",
      85,  115, "Nella norma",
      115, 130, "Alto",
      130, 160, "Molto alto"
    )
    
    ggplot() +
      geom_rect(data = bands,
                aes(xmin = -Inf, xmax = Inf, ymin = ymin, ymax = ymax, fill = band),
                alpha = 0.45, inherit.aes = FALSE) +
      scale_fill_manual(values = COLORS_LEVELS) +
      geom_hline(yintercept = c(70, 85, 115, 130), linewidth = 0.3, alpha = 0.35) +
      geom_hline(yintercept = 100, linewidth = 0.4, alpha = 0.5) +
      geom_point(data = df %>% filter(!is.na(SS)), aes(x = abbr, y = SS), size = 3.4, colour = VERDE) +
      geom_line(data = df %>% filter(!is.na(SS)), aes(x = abbr, y = SS, group = 1), linewidth = 0.7, colour = VERDE) +
      scale_y_continuous(limits = c(40, 160), breaks = c(40, 55, 70, 85, 100, 115, 130, 145, 160)) +
      labs(x = NULL, y = "Punteggio standardizzato (SS)") +
      guides(fill = "none") +
      theme_bii(14) +
      theme(panel.grid.major.x = element_blank())
  })
  
  # ============================================================
  # INDICI radar – etichette: abbreviazioni
  # ============================================================
  output$indices_radar <- renderPlot({
    res <- results(); req(isTRUE(res$ok))
    
    idx_names <- active_index_ids(res)
    
    labs <- unname(INDEX_ABBR_PLOT[idx_names])
    vals <- sapply(idx_names, function(nm) {
      if (nm == "QI_totale") return(res$ss_totale)
      if (nm == "QI_rapido") return(res$ss_rapido)
      res$ind_ss[[nm]]
    })
    
    df_path <- make_radar_df(labels = labs, values = vals)
    
    grid_r <- c(70, 85, 100, 115, 130)
    grid_df <- tidyr::expand_grid(axis = factor(labs, levels = labs), r = grid_r) %>%
      arrange(r, axis)
    
    ggplot() +
      geom_path(data = grid_df, aes(x = axis, y = r, group = r), linewidth = 0.4, alpha = 0.35) +
      geom_point(data = df_path, aes(x = axis, y = value), size = 3, colour = VERDE) +
      geom_path(data = df_path, aes(x = axis, y = value, group = seg), linewidth = 0.9, colour = VERDE) +
      coord_polar(start = -pi/2, clip = "off") +
      scale_y_continuous(limits = c(40, 160), breaks = grid_r) +
      labs(x = NULL, y = NULL) +
      theme_bii(13) +
      theme(
        panel.grid = element_blank(),
        axis.text.x = element_text(size = 11),
        plot.margin = margin(20, 60, 20, 60)
      )
  })
  
  # ============================================================
  # BOX INDICI (sotto grafici, sopra tabella)
  # ============================================================
  output$index_boxes <- renderUI({
    res <- results(); req(isTRUE(res$ok))
    
    idx_names <- active_index_ids(res)
    
    get_ss <- function(nm) {
      if (nm == "QI_totale") return(res$ss_totale)
      if (nm == "QI_rapido") return(res$ss_rapido)
      res$ind_ss[[nm]]
    }
    
    tagList(lapply(idx_names, function(nm) {
      ss <- suppressWarnings(as.numeric(get_ss(nm)))
      rk <- class_ss(ss)
      
      div(
        class = "indice", style = sprintf("border-left-color:%s;", rk$color),
        h4(HTML(sprintf("%s", INDEX_LABELS[[nm]]))),
        p(class = "valore", ifelse(is.na(ss), "–", as.integer(round(ss)))),
        if (!is.na(ss)) {
          total <- if (nm == "QI_totale") res$sumpp_totale else if (nm == "QI_rapido") res$sumpp_rapido else res$ind_sumpp[[nm]]
          row <- lookup_index_row(nm, res$age_group, total, indices_norms)
          p(sprintf("Intervallo di confidenza al 95%%: %d–%d. Percentile: %s.", as.integer(row$IC95_inf), as.integer(row$IC95_sup), format(row$percentile, decimal.mark = ",")))
        },
        p("Descrizione: ", tags$b(rk$label)),
        if (is.na(ss)) {
          p(HTML("<small>Calcolato solo se sono presenti i PP necessari (tutti i subtest richiesti per quell’indice).</small>"))
        } else {
          NULL
        }
      )
    }))
  })
  
  # ============================================================
  # TABELLA – mai "NA", label estese
  # ============================================================
  output$scores_table <- renderTable({
    res <- results(); req(isTRUE(res$ok))
    
    df_sub <- tibble(
      Voce = SUBTEST_INFO$label,
      `Grezzo` = as.numeric(res$raw[SUBTEST_INFO$abbr]),
      `Ponderato` = as.numeric(res$PP[SUBTEST_INFO$abbr]),
      `Standardizzato (indice)` = NA_real_
    )
    
    df_qi <- tibble()
    if (isTRUE(res$compute_totale)) {
      df_qi <- tibble(
        Voce = INDEX_LABELS[["QI_totale"]],
        `Grezzo` = NA_real_,
        `Ponderato` = res$sumpp_totale,
        `Standardizzato (indice)` = res$ss_totale
      )
    } else if (isTRUE(res$compute_rapido)) {
      df_qi <- tibble(
        Voce = INDEX_LABELS[["QI_rapido"]],
        `Grezzo` = NA_real_,
        `Ponderato` = res$sumpp_rapido,
        `Standardizzato (indice)` = res$ss_rapido
      )
    }
    
    df_idx <- tibble(
      Voce = unname(INDEX_LABELS[INDEX_IDS]),
      `Grezzo` = NA_real_,
      `Ponderato` = as.numeric(unlist(res$ind_sumpp[INDEX_IDS])),
      `Standardizzato (indice)` = as.numeric(unlist(res$ind_ss[INDEX_IDS]))
    )
    
    out <- bind_rows(df_sub, df_qi, df_idx) %>%
      mutate(
        `Grezzo` = fmt_blank(`Grezzo`),
        `Ponderato` = fmt_blank(`Ponderato`),
        `Standardizzato (indice)` = fmt_blank(`Standardizzato (indice)`)
      )
    
    out
  }, striped = TRUE, bordered = TRUE, spacing = "s")
}

shinyApp(ui, server)
