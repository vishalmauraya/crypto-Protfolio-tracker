# Crypto Portfolio Tracker

This is a Flutter application that allows users to track their cryptocurrency portfolios. Users can add cryptocurrencies, specify quantities, view real-time market prices, see the total value of each holding, and monitor the overall portfolio value.

## Features

*   **Splash Screen:** A dynamic splash screen with a subtle fade-in animation.
*   **Real-time Price Data:** Fetches current market prices for cryptocurrencies from CoinGecko API.
*   **Local Persistence:** User portfolio data (coins and quantities) is saved locally using `shared_preferences`.
*   **Portfolio Display:** Displays a list of owned cryptocurrencies, including name, symbol, quantity, current price, and total holding value.
*   **Total Portfolio Value:** Shows the sum of all cryptocurrency holdings.
*   **Pull-to-Refresh:** Manually refresh prices on the portfolio screen.
*   **Add Asset:** A bottom sheet for searching and adding new cryptocurrencies to the portfolio with quantity input and validation.
*   **Remove Asset:** Swipe-to-delete functionality for removing assets from the portfolio.
*   **Periodic Price Updates:** Automatic price refreshing every 5 minutes.
*   **Error Handling:** Robust error handling for API calls and local storage operations.
*   **Coin Logos:** Displays coin logos fetched from the CoinGecko API.
*   **Sorting:** Options to sort the portfolio list by name or holding value.
*   **Price Change Indication:** Visual indication (green/red arrows) for price changes since the last refresh.
*   **Dynamic UI Colors:** Portfolio total value and individual holding values change background and text color based on profit/loss (green for profit, red for loss, grey for neutral).

## Architectural Choices: MVVM with Riverpod

This application is built following the **Model-View-ViewModel (MVVM)** architectural pattern, leveraging **Riverpod** for state management. 

*   **Models:** Data structures like `Coin` and `PortfolioItem`.
*   **Views:** UI widgets such as `SplashScreen`, `PortfolioScreen`, and `AddAssetBottomSheet` that observe changes from ViewModels.
*   **ViewModels:** `PortfolioViewModel` and `AddAssetViewModel` encapsulate the UI logic and state, interacting with repositories and services. They expose streams or state objects that the Views can consume.
*   **Repositories:** `CoinRepository` and `PortfolioRepository` abstract data sources (API calls, local storage) from the ViewModels.
*   **Services:** `ApiClient` handles direct interaction with the CoinGecko API.

Riverpod is chosen for its compile-time safety, testability, and powerful dependency injection capabilities, making state management predictable and scalable.

## App Setup Steps

1.  **Clone the repository:**
    ```bash
    git clone <repository_url>
    cd crypto_portfolio_tracker
    ```
2.  **Install Flutter dependencies:**
    ```bash
    flutter pub get
    ```
3.  **Generate Riverpod code:**
    This project uses `riverpod_generator`. You need to run `build_runner` to generate the necessary `.g.dart` files.
    ```bash
    flutter pub run build_runner build --delete-conflicting-outputs
    ```
    Run this command whenever you make changes to Riverpod providers (e.g., adding new `@riverpod` annotations).

## How to Run the Application

1.  **Connect a device or start an emulator/simulator.**
2.  **Run the application:**
    ```bash
    flutter run
    ```

## Recorded Video

As an AI, I am unable to provide a recorded video of the performed task. However, the instructions above should help you set up and run the application to see the features in action.
