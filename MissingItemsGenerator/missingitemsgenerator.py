import re

ITEMS_TXT = "items.txt"
ITEMS_XML = "items.xml"
FINAL_OUTPUT = "converted_items.txt"


client_pattern = re.compile(r"Client ID:\s*(\d+)")
xml_item_pattern = re.compile(r'id="(\d+)".*name="([^"]+)"')

PRICES_FILE = "tibia_200_boss_items_min_prices.txt"

name_pattern = re.compile(r'itemName = "([^"]+)"')
sell_pattern = re.compile(r'sell = \d+')
price_line_pattern = re.compile(r"(.+?)\s*-\s*(\d+)")


def load_prices():
    """Load item prices from tibia_200_boss_items_min_prices.txt"""
    prices = {}

    with open(PRICES_FILE, "r", encoding="utf-8") as f:
        text = f.read()

    matches = price_line_pattern.findall(text)

    for name, price in matches:
        prices[name.lower()] = price

    return prices


def update_sell_prices():
    """Update sell values in converted_items.txt based on price list"""

    prices = load_prices()

    with open(FINAL_OUTPUT, "r", encoding="utf-8") as f:
        lines = f.readlines()

    updated_lines = []

    for line in lines:
        name_match = name_pattern.search(line)

        if name_match:
            item_name = name_match.group(1).lower()

            if item_name in prices:
                price = prices[item_name]
                line = sell_pattern.sub(f"sell = {price}", line)

        updated_lines.append(line)

    with open(FINAL_OUTPUT, "w", encoding="utf-8") as f:
        f.writelines(updated_lines)
        
        
def get_client_ids():
    """Extract valid client IDs from items.txt"""
    ids = set()

    with open(ITEMS_TXT, "r", encoding="utf-8") as f:
        for line in f:
            match = client_pattern.search(line)

            if match:
                cid = int(match.group(1))

                if 1 <= cid <= 55000:
                    ids.add(cid)

    return ids


def process_xml(client_ids):
    """Scan XML and immediately generate final output"""

    with open(ITEMS_XML, "r", encoding="utf-8") as xml, \
         open(FINAL_OUTPUT, "w", encoding="utf-8") as out:

        for line in xml:

            match = xml_item_pattern.search(line)

            if match:

                item_id = int(match.group(1))
                item_name = match.group(2)

                if item_id in client_ids:

                    formatted = f'\t{{ itemName = "{item_name}", clientId = {item_id}, sell = 1}},\n'
                    out.write(formatted)


def main():

    print("Reading client IDs...")
    client_ids = get_client_ids()

    print(f"Found {len(client_ids)} IDs")

    print("Processing items.xml...")
    process_xml(client_ids)

    print("Updating sell prices...")
    update_sell_prices()

    print("Finished.")
    print(f"Output saved to: {FINAL_OUTPUT}")


if __name__ == "__main__":
    main()