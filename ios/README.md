# Kokteyl Recipe - iOS App

iOS app for creating, browsing, and rating cocktail recipes.

## Requirements

- Xcode 15.0+
- iOS 16.0+
- Swift 5.9+

## Project Structure

```
ios/
├── KokteylRecipe/
│   ├── App/                    # App entry point and configuration
│   ├── Core/                   # Core functionality
│   │   ├── Networking/        # API client and network layer
│   │   ├── Auth/              # Authentication and token management
│   │   ├── Models/            # Data models
│   │   └── Utils/             # Helper utilities
│   ├── Features/              # Feature modules (MVVM)
│   │   ├── Auth/              # Login screens
│   │   ├── Recipes/           # Recipe list, detail, create
│   │   ├── Profile/           # User profile
│   │   └── Ingredients/       # Ingredient selection
│   └── Resources/             # Assets, strings, etc.
└── KokteylRecipeTests/
```

## Architecture

### MVVM Pattern

- **View**: SwiftUI views (UI only)
- **ViewModel**: `ObservableObject` managing state and business logic
- **Service**: Network calls and data operations
- **Model**: Codable structs for API communication

### State Management

- ViewModels use `@Published` properties for state
- Views observe with `@StateObject` or `@ObservedObject`
- `AuthSession` as `@EnvironmentObject` for global auth state

### Networking

- URLSession-based API client
- Result<T, Error> return types
- Automatic token refresh on 401 responses
- Tokens stored in Keychain

## Setup Instructions

### 1. Configure API Base URL

Edit `Core/Networking/APIClient.swift`:

```swift
private let baseURL = "http://localhost:8000/api"  // Update for production
```

### 2. Configure Social Auth

Add URL schemes and configure OAuth clients:

- Google Sign-In
- Facebook SDK

### 3. Build and Run

Open `KokteylRecipe.xcodeproj` in Xcode and run on simulator or device.

## Key Features

### Authentication

- Google OAuth login
- Facebook OAuth login
- JWT token management with automatic refresh
- Keychain storage for tokens

### Recipes

- Browse all recipes
- Filter by ingredients
- View recipe details with ratings
- Create new recipes
- Rate recipes (1-10)

### Profile

- View user profile
- See user's created recipes

## Development Guidelines

See project documentation:

- `docs/02-requirements.md` - Feature requirements
- `docs/03-data-model.md` - Data models
- `docs/04-api-contract.md` - API endpoints
- `docs/05-ios-guidelines.md` - iOS/SwiftUI patterns
- `docs/08-testing.md` - Testing requirements

## Code Patterns

### ViewModel Example

```swift
class RecipeListViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service: RecipeService

    func fetchRecipes() {
        isLoading = true
        service.getRecipes { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let recipes):
                    self?.recipes = recipes
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
```

### Service Example

```swift
class RecipeService {
    private let client: APIClient

    func getRecipes(completion: @escaping (Result<[Recipe], Error>) -> Void) {
        client.request(endpoint: "/recipes", method: .get, completion: completion)
    }
}
```

## Testing

Run tests in Xcode:

- Cmd+U to run all tests
- Test ViewModel state transitions
- Test API response decoding
- Test authentication flows

## Dependencies

- No external dependencies required for MVP
- Native URLSession for networking
- Native Keychain for secure storage
- SwiftUI for UI

## Next Steps

After initial setup:

1. Configure social auth credentials
2. Update API base URL
3. Add app icons and launch screen
4. Test on physical device
5. Configure App Store Connect
