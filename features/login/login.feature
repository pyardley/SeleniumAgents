@smoke @login
Feature: Login
  As a registered user
  I want to log in with valid credentials
  So that I can access the product inventory

  Scenario: 1.1 - Valid credentials log in successfully
    Given I navigate to the Swag Labs login page
    Then the login form is displayed with username, password and login button
    When I log in as "standard_user" with password "secret_sauce"
    Then I am on the inventory page
    And the page heading reads "Products"
    And six product cards are visible

  @regression
  Scenario: 1.2 - Empty form shows username required error
    Given I navigate to the Swag Labs login page
    When I click the Login button without entering credentials
    Then I see the error message "Epic sadface: Username is required"
    And both input fields display an error indicator icon
    And the URL remains on the login page

  @regression
  Scenario Outline: 1.3-1.4 - Invalid credentials are rejected with an error
    Given I navigate to the Swag Labs login page
    When I log in as "<username>" with password "<password>"
    Then I see the error message "<error_message>"
    And the URL remains on the login page

    Examples:
      | username        | password      | error_message                                                             |
      | standard_user   | wrongpassword | Epic sadface: Username and password do not match any user in this service |
      | locked_out_user | secret_sauce  | Epic sadface: Sorry, this user has been locked out.                       |

  @smoke @regression
  Scenario: 1.5 - Logged-in user can log out
    Given I navigate to the Swag Labs login page
    When I log in as "standard_user" with password "secret_sauce"
    Then I am on the inventory page
    When I open the navigation menu
    Then the navigation menu contains links "All Items", "About", "Logout" and "Reset App State"
    When I click the Logout link
    Then the URL returns to the login page
    And the login form is displayed with username, password and login button
