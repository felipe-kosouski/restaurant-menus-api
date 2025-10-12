class MenuImporter
  Result = Struct.new(:success?, :logs, :errors, keyword_init: true)
  MENU_ITEM_KEYS = %i[menu_items dishes].freeze

  def self.call(json_data)
    new(json_data).call
  end

  def initialize(json_data)
    @data = json_data.with_indifferent_access
    @logs = []
    @errors = []
  end

  def call
    import_data
    Result.new(success?: @errors.empty?, logs: @logs, errors: @errors)
  end

  private

  def import_data
    return handle_invalid_format unless valid_data_format?

    @data[:restaurants].each_with_index do |restaurant_data, index|
      import_restaurant(restaurant_data, index)
    end
  end

  def valid_data_format?
    @data[:restaurants].is_a?(Array)
  end

  def handle_invalid_format
    @errors << "Invalid data format: Top level 'restaurants' array not found"
  end

  def import_restaurant(restaurant_data, index)
    ActiveRecord::Base.transaction do
      log("--- Processing Restaurant ##{index + 1} ---")
      restaurant = find_or_create_restaurant(restaurant_data["name"])
      import_menus(restaurant, restaurant_data[:menus])
    end
  rescue ActiveRecord::RecordInvalid => e
    handle_validation_error(restaurant_data["name"], e)
  rescue StandardError => e
    handle_unexpected_error(restaurant_data["name"], e)
  end

  def find_or_create_restaurant(name)
    Restaurant.find_or_create_by!(name: name).tap do |restaurant|
      log("Found or created restaurant: '#{restaurant.name}'")
    end
  end

  def import_menus(restaurant, menus_data)
    menus_data.each do |menu_data|
      process_menu(restaurant, menu_data)
    end
  end

  def process_menu(restaurant, menu_data)
    menu = restaurant.menus.find_or_create_by!(name: menu_data["name"])
    log("Processing menu: '#{menu.name}' for restaurant '#{restaurant.name}'")

    menu_items = extract_menu_items(menu_data)
    import_menu_items(menu, menu_items)
  end

  def extract_menu_items(menu_data)
    MENU_ITEM_KEYS.each do |key|
      return menu_data[key] if menu_data[key].present?
    end

    log("Warning: No menu items found. Supported keys: #{MENU_ITEM_KEYS.join(', ')}")
    []
  end

  def import_menu_items(menu, items_data)
    items_data.each do |item_data|
      process_menu_item(menu, item_data)
    end
  end

  def process_menu_item(menu, item_data)
    menu_item = MenuItem.find_or_create_by!(name: item_data["name"])
    menu_entry = menu.menu_entries.find_or_initialize_by(menu_item: menu_item)

    menu_entry.price_in_dollars = item_data["price"]
    menu_entry.save!

    log("Added/Updated menu item '#{menu_item.name}' with price #{menu_entry.price} in menu '#{menu.name}'")
  end

  def handle_validation_error(restaurant_name, error)
    @errors << "Failed to import restaurant '#{restaurant_name}': #{error.message}"
    log("Import for restaurant '#{restaurant_name}' failed and was rolled back: #{error.message}")
  end

  def handle_unexpected_error(restaurant_name, error)
    @errors << "An unexpected error occurred for restaurant '#{restaurant_name}': #{error.message}"
    log("Error for restaurant '#{restaurant_name}': #{error.message}")
    raise error
  end

  def log(message)
    Rails.logger.info("[MenuImporter] #{message}")
    @logs << message
  end
end
