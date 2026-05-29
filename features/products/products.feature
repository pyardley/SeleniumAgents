@smoke @products
Feature: Product listing page
  As a logged-in shopper
  I want to browse, sort and manage items on the product listing page
  So that I can find and add the right products before checking out

  Background:
    Given I navigate to the Swag Labs login page
    When I log in as "standard_user" with password "secret_sauce"
    Then I am on the inventory page

  # 2.1 -----------------------------------------------------------------------
  Scenario: 2.1 - Products page displays all six items
    Then exactly 6 product cards are displayed
    And each card shows an image, name, description, price and Add to cart button
    And the following products are visible with their prices:
      | name                                | price   |
      | Sauce Labs Backpack                 | $29.99  |
      | Sauce Labs Bike Light               | $9.99   |
      | Sauce Labs Bolt T-Shirt             | $15.99  |
      | Sauce Labs Fleece Jacket            | $49.99  |
      | Sauce Labs Onesie                   | $7.99   |
      | Test.allTheThings() T-Shirt (Red)   | $15.99  |

  # 2.2 – 2.4 -----------------------------------------------------------------
  @regression
  Scenario Outline: 2.2-2.4 - Sort products by <sort_label>
    When I select "<sort_label>" from the sort dropdown
    Then the first product listed is "<first_product>"
    And the last product listed is "<last_product>"

    Examples:
      | sort_label            | first_product                      | last_product            |
      | Name (Z to A)         | Test.allTheThings() T-Shirt (Red)  | Sauce Labs Backpack     |
      | Price (low to high)   | Sauce Labs Onesie                  | Sauce Labs Fleece Jacket|
      | Price (high to low)   | Sauce Labs Fleece Jacket           | Sauce Labs Onesie       |

  # 2.5 -----------------------------------------------------------------------
  @regression
  Scenario: 2.5 - Add to cart from listing updates badge and toggles button
    Then the cart badge is not visible
    When I click Add to cart for "Sauce Labs Backpack"
    Then the cart badge shows "1"
    And the product button for "Sauce Labs Backpack" reads "Remove"
    When I click Add to cart for "Sauce Labs Bike Light"
    Then the cart badge shows "2"

  # 2.6 -----------------------------------------------------------------------
  @regression
  Scenario: 2.6 - Remove from listing restores Add to cart button
    When I click Add to cart for "Sauce Labs Backpack"
    Then the cart badge shows "1"
    And the product button for "Sauce Labs Backpack" reads "Remove"
    When I click Remove for "Sauce Labs Backpack"
    Then the cart badge is not visible
    And the product button for "Sauce Labs Backpack" reads "Add to cart"
