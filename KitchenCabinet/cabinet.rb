module KitchenCabinet
  module Cabinet

    COMPONENT_NAME = "KitchenCabinet" unless defined?(COMPONENT_NAME)
    MODEL_ATTR = "KitchenCabinetInstanceID"

    # =========================
    # PANELE
    # =========================

    # Panel poziomy / plecy
    # XY -> pushpull Z
    def self.panel_xy(ents, x, y, z, w, d, h)
      face = ents.add_face(
        [x,     y,     z],
        [x + w, y,     z],
        [x + w, y + d, z],
        [x,     y + d, z]
      )
      face.pushpull(h) if face
    end

    # Panel pionowy (boki)
    # YZ -> pushpull X
    def self.panel_yz(ents, x, y, z, d, h, t)
      face = ents.add_face(
        [x, y,     z],
        [x, y + d, z],
        [x, y + d, z + h],
        [x, y,     z + h]
      )
      face.pushpull(t) if face
    end

    # =========================
    # DIALOG
    # =========================

    def self.show_dialog
      dlg = UI::HtmlDialog.new(
        dialog_title: "Kitchen Cabinet",
        width: 300,
        height: 300,
        style: UI::HtmlDialog::STYLE_DIALOG
      )
      dlg.set_file(File.join(__dir__, "dialog.html"))
      dlg.add_action_callback("create") { |_, params| create_or_update(params) }
      dlg.show
    end

    # =========================
    # TWORZENIE / AKTUALIZACJA
    # =========================

    def self.create_or_update(p)
      model = Sketchup.active_model
      model.start_operation("Kitchen Cabinet", true)

      comp = model.definitions[COMPONENT_NAME] ||
             model.definitions.add(COMPONENT_NAME)

      instance_id = model.get_attribute("KitchenCabinetPlugin", MODEL_ATTR)
      instance = model.entities.find { |e|
        e.is_a?(Sketchup::ComponentInstance) &&
        e.persistent_id == instance_id
      } if instance_id

      comp.entities.clear!
      ents = comp.entities

      w = p["width"].to_f.mm
      h = p["height"].to_f.mm
      d = p["depth"].to_f.mm
      t = p["thickness"].to_f.mm
      shelves = (p["shelves"] || 0).to_i

      # =========================
      # GEOMETRIA
      # =========================

      # BOKI (POPRAWIONE)
      panel_yz(ents, 0,     0, 0, d, h, t)        # lewy
      panel_yz(ents, w - t, 0, 0, d, h, t)        # prawy

      # DÓŁ / GÓRA
      panel_xy(ents, 0, 0,     0,     w, d, t)    # dół
      panel_xy(ents, 0, 0, h - t,     w, d, t)    # góra

      # PLECY
      panel_xy(ents, 0, d - t, 0,     w, t, h)

      # FRONT (prosty)
      panel_xy(ents, 0, 0, t, w, t, h - 2 * t)

      # PÓŁKI
      if shelves > 0
        step = (h - 2 * t) / (shelves + 1)
        1.upto(shelves) do |i|
          z_pos = t + i * step
          panel_xy(
            ents,
            t, 0, z_pos,
            w - 2 * t,
            d - t,
            t
          )
        end
      end

      # =========================
      # INSTANCJA
      # =========================

      if instance.nil?
        instance = model.active_entities.add_instance(
          comp, Geom::Transformation.new
        )
        model.set_attribute(
          "KitchenCabinetPlugin",
          MODEL_ATTR,
          instance.persistent_id
        )
      end

      model.commit_operation
    end

  end
end
