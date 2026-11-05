# format_classification ---------------------------------------------------

test_that("format_classification builds the API syntax", {
  expect_null(format_classification(NULL))
  expect_identical(
    format_classification(list("226" = c(4844, 96608))),
    "226[4844,96608]"
  )
  expect_identical(format_classification(list("218" = 4780)), "218[4780]")
  expect_identical(
    format_classification(list("226" = c(4844, 96608), "218" = 4780)),
    "226[4844,96608]|218[4780]"
  )
  expect_identical(format_classification(list("226" = "all")), "226[all]")
  expect_identical(format_classification(list("226" = "todos")), "226[all]")
})

test_that("format_classification rejects unnamed input", {
  expect_error(format_classification("226"), "named list")
  expect_error(format_classification(list(1, 2)), "named list")
})

# format_localities --------------------------------------------------------

test_that("format_localities accepts all documented forms", {
  expect_identical(format_localities("BR"), "BR")
  expect_identical(format_localities("N3"), "N3")
  expect_identical(format_localities(c("N3", "N6")), "N3|N6")
  expect_identical(
    format_localities(list(N6 = c(3550308, 3304557))),
    "N6[3550308,3304557]"
  )
  expect_identical(
    format_localities(list(N3 = c(33, 35), N6 = 5208707)),
    "N3[33,35]|N6[5208707]"
  )
})

test_that("format_localities rejects unnamed lists", {
  expect_error(format_localities(list(1, 2)), "named list")
})

# format_periods ------------------------------------------------------------

test_that("format_periods handles last-N, vectors and ranges", {
  expect_identical(format_periods(NULL), "-6")
  expect_identical(format_periods(-6), "-6")
  expect_identical(format_periods(c(201701, 201702)), "201701|201702")
  expect_identical(format_periods("201701-201712"), "201701-201712")
})

# format_variable -----------------------------------------------------------

test_that("format_variable handles NULL, all and vectors", {
  expect_identical(format_variable(NULL), "allxp")
  expect_identical(format_variable("all"), "all")
  expect_identical(format_variable("todas"), "all")
  expect_identical(format_variable(c(284, 285)), "284|285")
  expect_identical(format_variable(214), "214")
})

# pluck_chr -------------------------------------------------------------------

test_that("pluck_chr walks nested lists safely", {
  x <- list(a = list(b = "value"), n = 42)
  expect_identical(pluck_chr(x, "a", "b"), "value")
  expect_identical(pluck_chr(x, "n"), "42")
  expect_true(is.na(pluck_chr(x, "missing")))
  expect_identical(pluck_chr(x, "missing", .default = "d"), "d")
})

# parse_ibge_value ------------------------------------------------------------

test_that("parse_ibge_value converts IBGE special codes", {
  expect_identical(
    parse_ibge_value(c("1.5", "10", "-", "..", "...", "X", NA)),
    c(1.5, 10, 0, NA, NA, NA, NA)
  )
  # Numeric input is returned untouched
  expect_identical(parse_ibge_value(c(1, 2.5)), c(1, 2.5))
})

test_that("http_error_hint only mentions the size limit for data requests", {
  expect_match(http_error_hint(500, data_request = TRUE), "result-size")
  expect_no_match(http_error_hint(500, data_request = FALSE), "100,000")
  expect_match(http_error_hint(500, data_request = FALSE), "non-existent")
  expect_null(http_error_hint(404))
})

test_that("abort_api_error keeps the status line and the hint as separate bullets", {
  req <- httr2::request("https://example.invalid/agregados/1/variaveis/1")
  cnd <- httr2::with_mocked_responses(
    function(req) httr2::response(status_code = 500),
    rlang::catch_cnd(
      tryCatch(
        httr2::req_perform(req),
        error = function(e) {
          abort_api_error(e, "https://example.invalid/x", hint = function(status) {
            http_error_hint(status, data_request = TRUE)
          })
        }
      ),
      "error"
    )
  )
  msg <- cli::ansi_strip(conditionMessage(cnd))
  expect_match(msg, "Failed to access the IBGE API\\.")
  # status line ends its own line; the hint starts on the next bullet
  expect_match(msg, "HTTP 500 Internal Server Error\\.\n")
  expect_match(msg, "result-size limit")
  expect_match(msg, "URL: <?https://example.invalid/x")

  # non-HTTP failures keep every line of the original message
  cnd2 <- rlang::catch_cnd(
    abort_api_error(
      simpleError("Failed to perform HTTP request.\nCaused by error: Could not resolve host {x}"),
      "https://example.invalid/y", api = "IBGE Metadata API"
    ),
    "error"
  )
  msg2 <- cli::ansi_strip(conditionMessage(cnd2))
  expect_match(msg2, "Failed to access the IBGE Metadata API\\.")
  expect_match(msg2, "Failed to perform HTTP request\\.\n")
  expect_match(msg2, "Could not resolve host \\{x\\}", fixed = FALSE)
})
