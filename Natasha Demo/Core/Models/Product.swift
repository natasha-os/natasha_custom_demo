import Foundation

struct Product: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let points: Int
    let imageName: String
    let category: ProductCategory
    let description: String

    enum ProductCategory: String, CaseIterable {
        case giftCard = "Gift Cards"
        case food = "Food"
        case drink = "Drinks"
        case merchandise = "Merchandise"
    }

    // SF Symbol fallback for product images
    var systemImageName: String {
        switch imageName {
        case "amazon": return "gift.fill"
        case "starbucks": return "cup.and.saucer.fill"
        case "sandwich": return "takeoutbag.and.cup.and.straw.fill"
        case "pizza": return "flame.fill"
        case "salad": return "leaf.fill"
        case "coffee": return "mug.fill"
        case "smoothie": return "waterbottle.fill"
        case "energy_drink": return "bolt.fill"
        default: return "bag.fill"
        }
    }

    static let catalog: [Product] = [
        Product(title: "$10 Amazon Gift Card", points: 1000, imageName: "amazon",
                category: .giftCard, description: "Redeem for an Amazon e-gift card"),
        Product(title: "$25 Starbucks Gift Card", points: 2500, imageName: "starbucks",
                category: .giftCard, description: "Enjoy your favorite Starbucks drinks"),
        Product(title: "Free Sandwich", points: 500, imageName: "sandwich",
                category: .food, description: "Fresh deli sandwich of your choice"),
        Product(title: "Gourmet Pizza Slice", points: 750, imageName: "pizza",
                category: .food, description: "Wood-fired artisan pizza slice"),
        Product(title: "Fresh Salad Bowl", points: 400, imageName: "salad",
                category: .food, description: "Crisp garden salad with dressing"),
        Product(title: "Premium Coffee", points: 200, imageName: "coffee",
                category: .drink, description: "Single-origin premium brew"),
        Product(title: "Fresh Smoothie", points: 300, imageName: "smoothie",
                category: .drink, description: "Blended fruit smoothie"),
        Product(title: "Energy Drink", points: 150, imageName: "energy_drink",
                category: .drink, description: "Boost your energy on the go")
    ]
}
