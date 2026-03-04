class CliProgressBar
  def self.print_progress(current, total, title = "Processando", title_width = 30)
    percent = total.zero? ? 100 : (current.to_f / total * 100).to_i
    filled = (percent / 2).to_i
    empty = 50 - filled

    bar = ("█" * filled) + ("░" * empty)
    padded_title = title.ljust(title_width)

    print "\r#{padded_title} |#{bar}| #{current}/#{total} (#{percent}%)"
    $stdout.flush
    puts "\n" if current == total || total.zero?
  end
end
