# Plik główny pluginu
module KitchenCabinet
  # Auto reload przy zmianach w VS Code
  folder = File.dirname(__FILE__)
  Dir.glob("#{folder}/KitchenCabinet/*.rb").each { |f| load f }

  unless file_loaded?(__FILE__)
    UI.menu("Extensions").add_item("Kitchen Cabinet") {
      Cabinet.show_dialog
    }
    file_loaded(__FILE__)
  end
end
