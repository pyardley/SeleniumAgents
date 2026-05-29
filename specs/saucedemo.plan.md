# Swag Labs (SauceDemo) Test Plan

## Application Overview

Swag Labs is a demo e-commerce application at https://www.saucedemo.com. It provides a login page, a product inventory listing with sorting, individual product detail pages, a shopping cart, and a three-page checkout flow (information → overview → confirmation). Six test user accounts exist with a shared password; one account is locked out. All tests target Selenium WebDriver + Capybara + Cucumber (Ruby).

## Test Scenarios

### 1. Login

**Seed:** `features/support/hooks.rb`

#### 1.1. Valid credentials log in successfully

**File:** `features/login/login.feature`

**Steps:**
  1. Navigate to https://www.saucedemo.com/
    - expect: Login page is displayed with Username and Password fields and a Login button
  2. Fill in Username with 'standard_user' and Password with 'secret_sauce'
  3. Click the Login button
    - expect: URL changes to /inventory.html
    - expect: Page heading reads 'Products'
    - expect: Six product cards are visible

#### 1.2. Empty form shows username required error

**File:** `features/login/login.feature`

**Steps:**
  1. Navigate to https://www.saucedemo.com/
  2. Leave Username and Password empty and click Login
    - expect: Error message 'Epic sadface: Username is required' is displayed
    - expect: Both input fields show an error indicator icon
    - expect: URL remains on the login page

#### 1.3. Wrong password shows credentials error

**File:** `features/login/login.feature`

**Steps:**
  1. Navigate to https://www.saucedemo.com/
  2. Enter 'standard_user' as Username and 'wrongpassword' as Password, then click Login
    - expect: Error message 'Epic sadface: Username and password do not match any user in this service' is displayed
    - expect: URL remains on the login page

#### 1.4. Locked-out user is refused entry

**File:** `features/login/login.feature`

**Steps:**
  1. Navigate to https://www.saucedemo.com/
  2. Enter 'locked_out_user' as Username and 'secret_sauce' as Password, then click Login
    - expect: Error message 'Epic sadface: Sorry, this user has been locked out.' is displayed
    - expect: URL remains on the login page

#### 1.5. Logged-in user can log out

**File:** `features/login/login.feature`

**Steps:**
  1. Log in as standard_user / secret_sauce and land on /inventory.html
  2. Click the hamburger menu (Open Menu button)
    - expect: Navigation menu slides open with links: All Items, About, Logout, Reset App State
  3. Click the Logout link
    - expect: URL returns to https://www.saucedemo.com/
    - expect: Login form is displayed

### 2. Product Listing

**Seed:** `features/support/hooks.rb`

#### 2.1. Products page displays all six items

**File:** `features/products/products.feature`

**Steps:**
  1. Log in as standard_user and navigate to /inventory.html
  2. Inspect the product grid
    - expect: Exactly 6 product cards are displayed
    - expect: Each card shows a product image, name, description, price, and 'Add to cart' button
    - expect: Products visible: Sauce Labs Backpack ($29.99), Sauce Labs Bike Light ($9.99), Sauce Labs Bolt T-Shirt ($15.99), Sauce Labs Fleece Jacket ($49.99), Sauce Labs Onesie ($7.99), Test.allTheThings() T-Shirt (Red) ($15.99)

#### 2.2. Sort products by Name Z to A

**File:** `features/products/products.feature`

**Steps:**
  1. Log in as standard_user
  2. Select 'Name (Z to A)' from the sort dropdown
    - expect: Products are reordered with 'Test.allTheThings() T-Shirt (Red)' first and 'Sauce Labs Backpack' last

#### 2.3. Sort products by Price low to high

**File:** `features/products/products.feature`

**Steps:**
  1. Log in as standard_user
  2. Select 'Price (low to high)' from the sort dropdown
    - expect: Products are ordered from cheapest to most expensive: Onesie ($7.99) first, Fleece Jacket ($49.99) last

#### 2.4. Sort products by Price high to low

**File:** `features/products/products.feature`

**Steps:**
  1. Log in as standard_user
  2. Select 'Price (high to low)' from the sort dropdown
    - expect: Products are ordered from most expensive to cheapest: Fleece Jacket ($49.99) first, Onesie ($7.99) last

#### 2.5. Add to cart from listing updates badge and toggles button

**File:** `features/products/products.feature`

**Steps:**
  1. Log in as standard_user
    - expect: Cart badge is not visible
  2. Click 'Add to cart' on the Sauce Labs Backpack card
    - expect: Cart badge appears showing '1'
    - expect: The button on the Backpack card changes to 'Remove'
  3. Click 'Add to cart' on the Sauce Labs Bike Light card
    - expect: Cart badge updates to '2'

#### 2.6. Remove from listing restores Add to cart button

**File:** `features/products/products.feature`

**Steps:**
  1. Log in as standard_user and add the Sauce Labs Backpack to the cart
    - expect: Cart badge shows '1'
    - expect: Backpack button reads 'Remove'
  2. Click the 'Remove' button on the Backpack card
    - expect: Cart badge disappears or shows '0'
    - expect: Button reverts to 'Add to cart'

### 3. Product Detail

**Seed:** `features/support/hooks.rb`

#### 3.1. Clicking product name opens detail page

**File:** `features/products/product_detail.feature`

**Steps:**
  1. Log in as standard_user
  2. Click the 'Sauce Labs Backpack' name link on its product card
    - expect: URL changes to /inventory-item.html?id=4
    - expect: Page shows the product image, name 'Sauce Labs Backpack', full description, price '$29.99', and an 'Add to cart' button

#### 3.2. Clicking product image opens detail page

**File:** `features/products/product_detail.feature`

**Steps:**
  1. Log in as standard_user
  2. Click the product image of the Sauce Labs Bike Light
    - expect: URL changes to the Bike Light detail page
    - expect: Product name 'Sauce Labs Bike Light' and price '$9.99' are displayed

#### 3.3. Add to cart from detail page updates badge

**File:** `features/products/product_detail.feature`

**Steps:**
  1. Log in as standard_user and navigate to the Sauce Labs Backpack detail page
  2. Click 'Add to cart'
    - expect: Cart badge shows '1'
    - expect: Button changes to 'Remove'

#### 3.4. Back to products returns to inventory

**File:** `features/products/product_detail.feature`

**Steps:**
  1. Log in as standard_user and open any product detail page
  2. Click the 'Back to products' button
    - expect: URL returns to /inventory.html
    - expect: Product grid is displayed

### 4. Shopping Cart

**Seed:** `features/support/hooks.rb`

#### 4.1. Cart displays added items with correct details

**File:** `features/cart/cart.feature`

**Steps:**
  1. Log in as standard_user and add Sauce Labs Backpack ($29.99) to the cart
  2. Navigate to /cart.html
    - expect: Page heading reads 'Your Cart'
    - expect: Cart row shows quantity '1', name 'Sauce Labs Backpack', description text, price '$29.99', and a 'Remove' button
    - expect: 'Continue Shopping' and 'Checkout' buttons are present

#### 4.2. Remove item from cart

**File:** `features/cart/cart.feature`

**Steps:**
  1. Log in, add Sauce Labs Backpack to cart, and navigate to /cart.html
    - expect: One item is listed
  2. Click the 'Remove' button for Sauce Labs Backpack
    - expect: The item is removed from the cart list
    - expect: Cart badge disappears from the header

#### 4.3. Empty cart shows no items

**File:** `features/cart/cart.feature`

**Steps:**
  1. Log in as standard_user and navigate directly to /cart.html without adding any items
    - expect: Cart list is empty — no item rows displayed
    - expect: 'Continue Shopping' and 'Checkout' buttons are still present

#### 4.4. Continue Shopping returns to inventory

**File:** `features/cart/cart.feature`

**Steps:**
  1. Log in, navigate to /cart.html
  2. Click 'Continue Shopping'
    - expect: URL returns to /inventory.html
    - expect: Product grid is displayed

### 5. Checkout

**Seed:** `features/support/hooks.rb`

#### 5.1. Complete checkout happy path

**File:** `features/checkout/checkout.feature`

**Steps:**
  1. Log in as standard_user, add Sauce Labs Backpack to cart, navigate to /cart.html, click Checkout
    - expect: URL changes to /checkout-step-one.html
    - expect: Page heading reads 'Checkout: Your Information'
    - expect: First Name, Last Name, and Zip/Postal Code fields are displayed
  2. Fill in First Name 'John', Last Name 'Smith', Zip/Postal Code 'SW1A 1AA' and click Continue
    - expect: URL changes to /checkout-step-two.html
    - expect: Page heading reads 'Checkout: Overview'
  3. Review the overview page
    - expect: Order summary lists Sauce Labs Backpack qty 1 at $29.99
    - expect: Payment Information shows 'SauceCard #31337'
    - expect: Shipping shows 'Free Pony Express Delivery!'
    - expect: Item total: $29.99
    - expect: Tax: $2.40
    - expect: Total: $32.39
  4. Click Finish
    - expect: URL changes to /checkout-complete.html
    - expect: Page heading reads 'Checkout: Complete!'
    - expect: Heading 'Thank you for your order!' is visible
    - expect: Cart badge is no longer shown
  5. Click 'Back Home'
    - expect: URL returns to /inventory.html
    - expect: Product grid is displayed

#### 5.2. Checkout step one — empty form shows First Name required error

**File:** `features/checkout/checkout.feature`

**Steps:**
  1. Log in, add any item to cart, proceed to /checkout-step-one.html
  2. Leave all fields empty and click Continue
    - expect: Error message 'Error: First Name is required' is displayed
    - expect: Input fields show error indicator icons
    - expect: URL remains on /checkout-step-one.html

#### 5.3. Checkout step one — missing Last Name shows error

**File:** `features/checkout/checkout.feature`

**Steps:**
  1. Log in, add any item to cart, proceed to /checkout-step-one.html
  2. Fill in First Name 'John', leave Last Name empty, fill Zip 'SW1A 1AA', click Continue
    - expect: Error message 'Error: Last Name is required' is displayed

#### 5.4. Checkout step one — missing Zip shows error

**File:** `features/checkout/checkout.feature`

**Steps:**
  1. Log in, add any item to cart, proceed to /checkout-step-one.html
  2. Fill in First Name 'John', Last Name 'Smith', leave Zip empty, click Continue
    - expect: Error message 'Error: Postal Code is required' is displayed

#### 5.5. Cancel on step one returns to cart

**File:** `features/checkout/checkout.feature`

**Steps:**
  1. Log in, add any item to cart, proceed to /checkout-step-one.html
  2. Click Cancel
    - expect: URL returns to /cart.html
    - expect: Cart items are still present

#### 5.6. Cancel on step two returns to inventory

**File:** `features/checkout/checkout.feature`

**Steps:**
  1. Log in, add any item to cart, complete step one information, reach /checkout-step-two.html
  2. Click Cancel
    - expect: URL returns to /inventory.html
    - expect: Product grid is displayed
