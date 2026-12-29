module CurrencyHelper
  def format_currency(amount, **options)
    number_to_currency(
      amount,
      unit:      ENV.fetch("CURRENCY_SYMBOL", "Rp. "),
      delimiter: ENV.fetch("CURRENCY_DELIMITER", "."),
      separator: ENV.fetch("CURRENCY_COMMA_SEPARATOR", ","),
      format:    "%u%n",
      **options
    )
  end
end
