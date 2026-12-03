# ============================================================
# TABLEAU DE BORD - FREQUENTATION DES MUSEES (2014-2024)
# Application R Shiny
# ============================================================

# 1. Packages -------------------------------------------------
packages <- c("shiny", "bslib", "dplyr", "readr", "ggplot2",
              "plotly", "DT", "scales", "stringr", "tidyr", "bsicons")

packages_manquants <- packages[!vapply(packages, requireNamespace,
                                        logical(1), quietly = TRUE)]
if (length(packages_manquants) > 0) {
  install.packages(packages_manquants)
}

library(shiny)
library(bslib)
library(dplyr)
library(readr)
library(ggplot2)
library(plotly)
library(DT)
library(scales)
library(stringr)

# 2. Importation et préparation des données ------------------
# Placer le fichier CSV dans le même dossier que app.R.
fichier <- "ENTREES_ET_CATEGORIES_DE_PUBLIC.csv"

if (!file.exists(fichier)) {
  stop("Fichier introuvable : placez le CSV dans le même dossier que app.R.")
}

musees_brut <- read_delim(
  fichier,
  delim = ";",
  na = c("", "NA", "N/A"),
  show_col_types = FALSE,
  locale = locale(encoding = "UTF-8"),
  trim_ws = TRUE
)

colonnes_requises <- c("nom_du_musee", "region", "ville", "annee",
                       "payant", "gratuit", "total")
colonnes_absentes <- setdiff(colonnes_requises, names(musees_brut))

if (length(colonnes_absentes) > 0) {
  stop(paste("Colonnes absentes du fichier :",
             paste(colonnes_absentes, collapse = ", ")))
}

musees <- musees_brut %>%
  mutate(
    nom_du_musee = str_squish(as.character(nom_du_musee)),
    region = str_squish(as.character(region)),
    ville = str_squish(as.character(ville)),
    annee = as.integer(annee),
    across(c(payant, gratuit, total), as.numeric)
  ) %>%
  filter(
    !is.na(nom_du_musee), nom_du_musee != "",
    !is.na(annee),
    !is.na(total), total >= 0
  )

annees_disponibles <- sort(unique(musees$annee))
regions_disponibles <- sort(unique(na.omit(musees$region)))

# Couleurs catégorielles fixes : payant reste bleu et gratuit reste orange.
couleurs_public <- c("Payant" = "#2878B5", "Gratuit" = "#E69F00")

# 3. Interface ------------------------------------------------
ui <- page_sidebar(
  title = "Fréquentation des musées",
  sidebar = sidebar(
    width = 300,
    h5("Filtres"),
    sliderInput(
      "annees",
      "Période étudiée",
      min = min(annees_disponibles),
      max = max(annees_disponibles),
      value = range(annees_disponibles),
      sep = ""
    ),
    selectizeInput(
      "regions",
      "Région(s)",
      choices = regions_disponibles,
      selected = regions_disponibles,
      multiple = TRUE,
      options = list(placeholder = "Toutes les régions")
    ),
    selectizeInput(
      "musees",
      "Musée(s)",
      choices = sort(unique(musees$nom_du_musee)),
      selected = NULL,
      multiple = TRUE,
      options = list(placeholder = "Tous les musées")
    ),
    checkboxInput("exclure_zero", "Exclure les fréquentations nulles", FALSE),
    hr(),
    p(class = "text-muted",
      "Les filtres s'appliquent à l'ensemble des indicateurs et graphiques."),
    p(class = "text-muted",
      paste("Source : base fournie dans le cadre du cours.",
            "Période disponible :", min(annees_disponibles), "-",
            max(annees_disponibles)))
  ),
  theme = bs_theme(
    version = 5,
    bootswatch = "flatly",
    primary = "#245B78",
    base_font = font_google("Source Sans 3")
  ),
  tags$head(tags$style(HTML("
    .value-box { min-height: 120px; }
    .card { border-radius: 12px; }
    body { background-color: #F5F7FA; }
    h2 { font-weight: 650; }
  "))),
  navset_card_tab(
    nav_panel(
      "Vue d'ensemble",
      layout_column_wrap(
        width = 1/3,
        value_box(
          title = "Entrées cumulées",
          value = textOutput("kpi_total", inline = TRUE),
          showcase = bsicons::bs_icon("people-fill"),
          theme = "primary"
        ),
        value_box(
          title = "Musées présents",
          value = textOutput("kpi_musees", inline = TRUE),
          showcase = bsicons::bs_icon("building"),
          theme = "secondary"
        ),
        value_box(
          title = "Années sélectionnées",
          value = textOutput("kpi_annees", inline = TRUE),
          showcase = bsicons::bs_icon("calendar3"),
          theme = "success"
        )
      ),
      card(
        card_header("Évolution annuelle de la fréquentation"),
        plotlyOutput("graph_evolution", height = "390px"),
        card_footer("Une courbe est utilisée pour représenter l'évolution dans le temps. L'axe vertical commence à zéro.")
      ),
      layout_columns(
        card(
          card_header("Répartition des entrées payantes et gratuites"),
          plotlyOutput("graph_payant_gratuit", height = "340px")
        ),
        card(
          card_header("Fréquentation par région"),
          plotlyOutput("graph_regions", height = "340px")
        )
      )
    ),
    nav_panel(
      "Comparaison des musées",
      card(
        card_header("Les 10 musées les plus fréquentés sur la période"),
        plotlyOutput("graph_top_musees", height = "520px"),
        card_footer("Le classement repose sur la somme des entrées des années et des filtres sélectionnés. Les barres commencent à zéro.")
      ),
      card(
        card_header("Données agrégées par musée et par année"),
        DTOutput("table_musees")
      )
    ),
    nav_panel(
      "Méthode et intégrité",
      card(
        card_header("Règles d'intégrité graphique appliquées"),
        tags$ol(
          tags$li(tags$b("Échelle appropriée : "),
                  "les graphiques en barres utilisent une origine à zéro afin de ne pas exagérer les écarts."),
          tags$li(tags$b("Type de graphique adapté : "),
                  "une courbe représente l'évolution temporelle et des barres comparent les catégories."),
          tags$li(tags$b("Pas de double axe : "),
                  "les indicateurs sont présentés sur des graphiques séparés lorsque leurs unités ou échelles diffèrent."),
          tags$li(tags$b("Couleurs cohérentes : "),
                  "les entrées payantes et gratuites conservent les mêmes couleurs dans toutes les vues."),
          tags$li(tags$b("Rapport hauteur/largeur lisible : "),
                  "les graphiques disposent de dimensions adaptées et les libellés longs sont affichés horizontalement lorsque nécessaire."),
          tags$li(tags$b("Échelle temporelle explicite : "),
                  "les années sont affichées dans l'ordre chronologique et les valeurs manquantes ne sont pas remplacées par zéro."),
          tags$li(tags$b("Agrégation annoncée : "),
                  "les classements précisent qu'ils correspondent à une somme sur la période filtrée.")
        )
      ),
      card(
        card_header("Points de vigilance sur les données"),
        tags$ul(
          tags$li("La base couvre les années 2014 à 2024."),
          tags$li("Le nombre de musées renseignés varie selon les années : une évolution du total agrégé peut donc aussi dépendre de la couverture de la base."),
          tags$li("Certaines variables de catégories de public comportent des valeurs manquantes ; elles ne sont pas assimilées à zéro."),
          tags$li("Une fréquentation nulle est conservée par défaut : elle peut correspondre à une situation réelle ou à une donnée à vérifier.")
        ),
        p("Les résultats doivent être interprétés comme ceux de la base fournie, et non comme une mesure exhaustive garantie de l'ensemble des musées.")
      )
    )
  )
)

# 4. Serveur --------------------------------------------------
server <- function(input, output, session) {

  donnees_filtrees <- reactive({
    resultat <- musees %>%
      filter(annee >= input$annees[1],
             annee <= input$annees[2])

    if (!is.null(input$regions) && length(input$regions) > 0) {
      resultat <- resultat %>% filter(region %in% input$regions)
    }

    if (!is.null(input$musees) && length(input$musees) > 0) {
      resultat <- resultat %>% filter(nom_du_musee %in% input$musees)
    }

    if (isTRUE(input$exclure_zero)) {
      resultat <- resultat %>% filter(total > 0)
    }

    resultat
  })

  output$kpi_total <- renderText({
    total <- sum(donnees_filtrees()$total, na.rm = TRUE)
    comma(total, big.mark = " ", accuracy = 1)
  })

  output$kpi_musees <- renderText({
    n <- n_distinct(donnees_filtrees()$nom_du_musee)
    comma(n, big.mark = " ")
  })

  output$kpi_annees <- renderText({
    n <- n_distinct(donnees_filtrees()$annee)
    paste(n, ifelse(n > 1, "années", "année"))
  })

  output$graph_evolution <- renderPlotly({
    donnees <- donnees_filtrees() %>%
      group_by(annee) %>%
      summarise(entrees = sum(total, na.rm = TRUE), .groups = "drop")

    validate(need(nrow(donnees) > 0, "Aucune donnée pour les filtres sélectionnés."))

    p <- ggplot(donnees, aes(
      x = annee, y = entrees,
      text = paste0("Année : ", annee,
                    "<br>Entrées : ", comma(entrees, big.mark = " "))
    )) +
      geom_line(color = "#245B78", linewidth = 1.1) +
      geom_point(color = "#245B78", size = 2.8) +
      scale_x_continuous(breaks = sort(unique(donnees$annee))) +
      scale_y_continuous(
        limits = c(0, NA),
        labels = label_number(big.mark = " ", suffix = "")
      ) +
      labs(x = "Année", y = "Nombre d'entrées") +
      theme_minimal(base_size = 12) +
      theme(panel.grid.minor = element_blank(),
            axis.text.x = element_text(angle = 0, hjust = 0.5))

    ggplotly(p, tooltip = "text") %>% config(displayModeBar = FALSE)
  })

  output$graph_payant_gratuit <- renderPlotly({
    donnees <- donnees_filtrees() %>%
      summarise(
        Payant = sum(payant, na.rm = TRUE),
        Gratuit = sum(gratuit, na.rm = TRUE)
      ) %>%
      tidyr::pivot_longer(everything(),
                          names_to = "type_entree",
                          values_to = "entrees")

    validate(need(sum(donnees$entrees) > 0,
                  "Aucune donnée disponible pour cette sélection."))

    p <- ggplot(donnees, aes(
      x = type_entree, y = entrees, fill = type_entree,
      text = paste0(type_entree, " : ",
                    comma(entrees, big.mark = " "))
    )) +
      geom_col(width = 0.62) +
      scale_fill_manual(values = couleurs_public) +
      scale_y_continuous(limits = c(0, NA),
                         labels = label_number(big.mark = " ")) +
      labs(x = NULL, y = "Nombre d'entrées") +
      theme_minimal(base_size = 12) +
      theme(legend.position = "none",
            panel.grid.minor = element_blank())

    ggplotly(p, tooltip = "text") %>% config(displayModeBar = FALSE)
  })

  output$graph_regions <- renderPlotly({
    donnees <- donnees_filtrees() %>%
      group_by(region) %>%
      summarise(entrees = sum(total, na.rm = TRUE), .groups = "drop") %>%
      arrange(entrees) %>%
      slice_tail(n = 12)

    validate(need(nrow(donnees) > 0,
                  "Aucune donnée disponible pour cette sélection."))

    p <- ggplot(donnees, aes(
      x = entrees, y = reorder(region, entrees),
      text = paste0(region, "<br>Entrées : ",
                    comma(entrees, big.mark = " "))
    )) +
      geom_col(fill = "#4D91A8", width = 0.72) +
      scale_x_continuous(limits = c(0, NA),
                         labels = label_number(big.mark = " ")) +
      labs(x = "Nombre d'entrées", y = NULL) +
      theme_minimal(base_size = 11) +
      theme(panel.grid.minor = element_blank())

    ggplotly(p, tooltip = "text") %>% config(displayModeBar = FALSE)
  })

  output$graph_top_musees <- renderPlotly({
    donnees <- donnees_filtrees() %>%
      group_by(nom_du_musee) %>%
      summarise(entrees = sum(total, na.rm = TRUE), .groups = "drop") %>%
      arrange(desc(entrees)) %>%
      slice_head(n = 10) %>%
      arrange(entrees)

    validate(need(nrow(donnees) > 0,
                  "Aucune donnée disponible pour cette sélection."))

    p <- ggplot(donnees, aes(
      x = entrees, y = reorder(nom_du_musee, entrees),
      text = paste0(nom_du_musee, "<br>Entrées cumulées : ",
                    comma(entrees, big.mark = " "))
    )) +
      geom_col(fill = "#245B78", width = 0.72) +
      scale_x_continuous(limits = c(0, NA),
                         labels = label_number(big.mark = " ")) +
      labs(x = "Entrées cumulées sur la période", y = NULL) +
      theme_minimal(base_size = 11) +
      theme(panel.grid.minor = element_blank())

    ggplotly(p, tooltip = "text") %>% config(displayModeBar = FALSE)
  })

  output$table_musees <- renderDT({
    tableau <- donnees_filtrees() %>%
      group_by(nom_du_musee, ville, region) %>%
      summarise(
        annees = n_distinct(annee),
        entrees = sum(total, na.rm = TRUE),
        payant = sum(payant, na.rm = TRUE),
        gratuit = sum(gratuit, na.rm = TRUE),
        .groups = "drop"
      ) %>%
      arrange(desc(entrees))

    datatable(
      tableau,
      rownames = FALSE,
      options = list(pageLength = 10, scrollX = TRUE,
                     order = list(list(3, "desc"))),
      colnames = c("Musée", "Ville", "Région", "Années renseignées",
                   "Entrées", "Entrées payantes", "Entrées gratuites")
    ) %>%
      formatRound(columns = c("entrees", "payant", "gratuit"), digits = 0,
                  mark = " ")
  })
}

shinyApp(ui = ui, server = server)
