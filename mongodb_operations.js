// ============================================
// FlexiMart MongoDB Operations
// ============================================
// Task 2.2: MongoDB Implementation (Practical)
// Database: fleximart_nosql
// Collection: products
// Author: Student Name
// Date: January 2026
// ============================================

// ============================================
// SETUP INSTRUCTIONS
// ============================================
// 1. Ensure MongoDB is running: sudo systemctl start mongod
// 2. Connect to MongoDB shell: mongosh
// 3. Run this script: load('mongodb_operations.js')
// OR execute operations individually
// ============================================

// Connect to database
use fleximart_nosql;

// Clear existing data (for clean testing)
db.products.drop();

print("\n" + "=".repeat(70));
print("FLEXIMART MONGODB OPERATIONS");
print("=".repeat(70) + "\n");

// ============================================
// Operation 1: Load Data (1 mark)
// ============================================
// Description: Import the provided JSON file into collection 'products'
// Method: Using mongoimport command or insertMany()
// ============================================

print("Operation 1: Loading Product Catalog Data");
print("-".repeat(70));

// Note: For production use, run this in terminal:
// mongoimport --db fleximart_nosql --collection products --file products_catalog.json --jsonArray

// For script execution, we'll use insertMany with the data:
var productsData = [
  {
    "product_id": "ELEC001",
    "name": "Samsung Galaxy S21 Ultra",
    "category": "Electronics",
    "subcategory": "Smartphones",
    "price": 79999.00,
    "stock": 150,
    "specifications": {
      "brand": "Samsung",
      "ram": "12GB",
      "storage": "256GB",
      "screen_size": "6.8 inches",
      "processor": "Exynos 2100",
      "battery": "5000mAh",
      "camera": "108MP + 12MP + 10MP"
    },
    "reviews": [
      {
        "user_id": "U001",
        "username": "TechGuru",
        "rating": 5,
        "comment": "Excellent phone with amazing camera quality!",
        "date": "2024-01-15"
      },
      {
        "user_id": "U012",
        "username": "MobileUser",
        "rating": 4,
        "comment": "Great performance but a bit pricey.",
        "date": "2024-02-10"
      },
      {
        "user_id": "U023",
        "username": "PhotoEnthusiast",
        "rating": 5,
        "comment": "Best camera phone I've ever used!",
        "date": "2024-03-05"
      }
    ],
    "tags": ["flagship", "5G", "android", "photography"],
    "warranty_months": 12
  },
  {
    "product_id": "ELEC002",
    "name": "Apple MacBook Pro 14-inch",
    "category": "Electronics",
    "subcategory": "Laptops",
    "price": 189999.00,
    "stock": 45,
    "specifications": {
      "brand": "Apple",
      "processor": "M2 Pro",
      "ram": "16GB",
      "storage": "512GB SSD",
      "screen_size": "14 inches",
      "graphics": "Integrated GPU",
      "weight": "1.6 kg"
    },
    "reviews": [
      {
        "user_id": "U005",
        "username": "DevPro",
        "rating": 5,
        "comment": "Perfect for development work. Battery life is incredible!",
        "date": "2024-01-20"
      },
      {
        "user_id": "U018",
        "username": "Designer123",
        "rating": 5,
        "comment": "Handles heavy design software smoothly.",
        "date": "2024-02-15"
      }
    ],
    "tags": ["laptop", "macOS", "professional", "M2"],
    "warranty_months": 12
  },
  {
    "product_id": "ELEC003",
    "name": "Sony WH-1000XM5 Headphones",
    "category": "Electronics",
    "subcategory": "Audio",
    "price": 29990.00,
    "stock": 200,
    "specifications": {
      "brand": "Sony",
      "type": "Over-ear",
      "connectivity": "Bluetooth 5.2",
      "noise_cancellation": "Active",
      "battery_life": "30 hours",
      "weight": "250g"
    },
    "reviews": [
      {
        "user_id": "U007",
        "username": "MusicLover",
        "rating": 5,
        "comment": "Best noise cancellation in the market!",
        "date": "2024-01-25"
      },
      {
        "user_id": "U014",
        "username": "Audiophile",
        "rating": 4,
        "comment": "Great sound quality, very comfortable for long use.",
        "date": "2024-02-20"
      },
      {
        "user_id": "U029",
        "username": "Traveler",
        "rating": 5,
        "comment": "Perfect for flights and commutes!",
        "date": "2024-03-10"
      }
    ],
    "tags": ["headphones", "wireless", "noise-cancelling", "premium"],
    "warranty_months": 24
  },
  {
    "product_id": "ELEC004",
    "name": "Dell 27-inch 4K Monitor",
    "category": "Electronics",
    "subcategory": "Monitors",
    "price": 32999.00,
    "stock": 60,
    "specifications": {
      "brand": "Dell",
      "screen_size": "27 inches",
      "resolution": "3840x2160 (4K)",
      "refresh_rate": "60Hz",
      "panel_type": "IPS",
      "connectivity": "HDMI, DisplayPort, USB-C"
    },
    "reviews": [
      {
        "user_id": "U003",
        "username": "GraphicDesigner",
        "rating": 5,
        "comment": "Colors are accurate and vibrant. Perfect for design work.",
        "date": "2024-02-01"
      },
      {
        "user_id": "U021",
        "username": "Gamer99",
        "rating": 3,
        "comment": "Good for work but only 60Hz, not ideal for gaming.",
        "date": "2024-03-01"
      }
    ],
    "tags": ["monitor", "4K", "professional", "IPS"],
    "warranty_months": 36
  },
  {
    "product_id": "ELEC005",
    "name": "OnePlus Nord CE 3",
    "category": "Electronics",
    "subcategory": "Smartphones",
    "price": 26999.00,
    "stock": 180,
    "specifications": {
      "brand": "OnePlus",
      "ram": "8GB",
      "storage": "128GB",
      "screen_size": "6.7 inches",
      "processor": "Snapdragon 782G",
      "battery": "5000mAh",
      "camera": "50MP + 8MP + 2MP"
    },
    "reviews": [
      {
        "user_id": "U010",
        "username": "BudgetBuyer",
        "rating": 4,
        "comment": "Great value for money! Fast charging is amazing.",
        "date": "2024-02-10"
      },
      {
        "user_id": "U025",
        "username": "StudentTech",
        "rating": 4,
        "comment": "Perfect mid-range phone for students.",
        "date": "2024-03-12"
      }
    ],
    "tags": ["smartphone", "mid-range", "5G", "android", "fast-charging"],
    "warranty_months": 12
  },
  {
    "product_id": "ELEC006",
    "name": "Samsung 55-inch QLED TV",
    "category": "Electronics",
    "subcategory": "Televisions",
    "price": 64999.00,
    "stock": 35,
    "specifications": {
      "brand": "Samsung",
      "screen_size": "55 inches",
      "resolution": "3840x2160 (4K)",
      "display_type": "QLED",
      "smart_features": "Tizen OS, Voice Control",
      "refresh_rate": "120Hz"
    },
    "reviews": [
      {
        "user_id": "U008",
        "username": "MovieBuff",
        "rating": 5,
        "comment": "Picture quality is stunning! Great for movies.",
        "date": "2024-01-30"
      },
      {
        "user_id": "U019",
        "username": "GamingConsole",
        "rating": 4,
        "comment": "Good for PS5 gaming with 120Hz support.",
        "date": "2024-02-28"
      }
    ],
    "tags": ["TV", "QLED", "4K", "smart-tv", "120Hz"],
    "warranty_months": 24
  },
  {
    "product_id": "FASH001",
    "name": "Levi's 511 Slim Fit Jeans",
    "category": "Fashion",
    "subcategory": "Clothing",
    "price": 3499.00,
    "stock": 120,
    "specifications": {
      "brand": "Levi's",
      "material": "98% Cotton, 2% Elastane",
      "fit": "Slim",
      "color": "Dark Blue",
      "sizes_available": ["28", "30", "32", "34", "36", "38"],
      "care": "Machine wash cold"
    },
    "reviews": [
      {
        "user_id": "U002",
        "username": "FashionGuy",
        "rating": 5,
        "comment": "Perfect fit and very comfortable!",
        "date": "2024-01-18"
      },
      {
        "user_id": "U016",
        "username": "CasualWear",
        "rating": 4,
        "comment": "Good quality jeans, slight fade after few washes.",
        "date": "2024-02-22"
      },
      {
        "user_id": "U027",
        "username": "DenimLover",
        "rating": 5,
        "comment": "Best jeans I've owned. Worth every penny!",
        "date": "2024-03-15"
      }
    ],
    "tags": ["jeans", "denim", "casual", "mens-fashion"],
    "warranty_months": 3
  },
  {
    "product_id": "FASH002",
    "name": "Nike Air Max 270 Sneakers",
    "category": "Fashion",
    "subcategory": "Footwear",
    "price": 12995.00,
    "stock": 85,
    "specifications": {
      "brand": "Nike",
      "type": "Running Shoes",
      "material": "Mesh and Synthetic",
      "color": "Black/White",
      "sizes_available": ["7", "8", "9", "10", "11", "12"],
      "sole": "Air Max cushioning"
    },
    "reviews": [
      {
        "user_id": "U004",
        "username": "RunnerLife",
        "rating": 5,
        "comment": "Super comfortable for running and daily wear!",
        "date": "2024-01-22"
      },
      {
        "user_id": "U015",
        "username": "SneakerHead",
        "rating": 4,
        "comment": "Great style and comfort, a bit pricey though.",
        "date": "2024-02-18"
      }
    ],
    "tags": ["shoes", "sneakers", "running", "athletic", "nike"],
    "warranty_months": 6
  },
  {
    "product_id": "FASH003",
    "name": "Adidas Originals T-Shirt",
    "category": "Fashion",
    "subcategory": "Clothing",
    "price": 1499.00,
    "stock": 200,
    "specifications": {
      "brand": "Adidas",
      "material": "100% Cotton",
      "fit": "Regular",
      "color": "White with Black Logo",
      "sizes_available": ["S", "M", "L", "XL", "XXL"],
      "sleeve": "Short sleeve"
    },
    "reviews": [
      {
        "user_id": "U006",
        "username": "CasualStyle",
        "rating": 4,
        "comment": "Good quality t-shirt, comfortable fabric.",
        "date": "2024-02-05"
      },
      {
        "user_id": "U020",
        "username": "BasicWardrobe",
        "rating": 5,
        "comment": "Perfect for everyday wear. Classic design.",
        "date": "2024-03-08"
      },
      {
        "user_id": "U030",
        "username": "GymRat",
        "rating": 4,
        "comment": "Good for workouts, breathable material.",
        "date": "2024-03-20"
      }
    ],
    "tags": ["t-shirt", "casual", "cotton", "sportswear"],
    "warranty_months": 3
  },
  {
    "product_id": "FASH004",
    "name": "Puma RS-X Sneakers",
    "category": "Fashion",
    "subcategory": "Footwear",
    "price": 8999.00,
    "stock": 95,
    "specifications": {
      "brand": "Puma",
      "type": "Casual Sneakers",
      "material": "Leather and Mesh",
      "color": "Multi-color",
      "sizes_available": ["7", "8", "9", "10", "11"],
      "sole": "Rubber with RS cushioning"
    },
    "reviews": [
      {
        "user_id": "U009",
        "username": "StreetStyle",
        "rating": 4,
        "comment": "Stylish and comfortable, great for casual outings.",
        "date": "2024-02-12"
      },
      {
        "user_id": "U024",
        "username": "UrbanFashion",
        "rating": 5,
        "comment": "Love the retro design! Gets lots of compliments.",
        "date": "2024-03-16"
      }
    ],
    "tags": ["sneakers", "casual", "retro", "streetwear"],
    "warranty_months": 6
  },
  {
    "product_id": "FASH005",
    "name": "H&M Slim Fit Formal Shirt",
    "category": "Fashion",
    "subcategory": "Clothing",
    "price": 1999.00,
    "stock": 150,
    "specifications": {
      "brand": "H&M",
      "material": "Cotton blend",
      "fit": "Slim",
      "color": "Light Blue",
      "sizes_available": ["38", "40", "42", "44", "46"],
      "collar": "Spread collar",
      "sleeve": "Full sleeve"
    },
    "reviews": [
      {
        "user_id": "U011",
        "username": "OfficePro",
        "rating": 4,
        "comment": "Good quality for the price. Fits well.",
        "date": "2024-02-08"
      },
      {
        "user_id": "U022",
        "username": "CorporateStyle",
        "rating": 3,
        "comment": "Decent shirt but wrinkles easily.",
        "date": "2024-03-05"
      }
    ],
    "tags": ["shirt", "formal", "office-wear", "slim-fit"],
    "warranty_months": 3
  },
  {
    "product_id": "FASH006",
    "name": "Reebok Training Trackpants",
    "category": "Fashion",
    "subcategory": "Clothing",
    "price": 2299.00,
    "stock": 130,
    "specifications": {
      "brand": "Reebok",
      "material": "Polyester",
      "fit": "Regular",
      "color": "Black with White Stripes",
      "sizes_available": ["S", "M", "L", "XL", "XXL"],
      "features": "Elastic waistband, zippered pockets"
    },
    "reviews": [
      {
        "user_id": "U013",
        "username": "FitnessFreak",
        "rating": 5,
        "comment": "Perfect for gym and jogging. Very comfortable!",
        "date": "2024-02-15"
      },
      {
        "user_id": "U026",
        "username": "ActiveLifestyle",
        "rating": 4,
        "comment": "Good quality, lightweight and breathable.",
        "date": "2024-03-18"
      }
    ],
    "tags": ["trackpants", "sportswear", "gym", "athleisure"],
    "warranty_months": 3
  }
];

// Insert all products into the collection
var result = db.products.insertMany(productsData);

print("✓ Successfully loaded " + result.insertedIds.length + " products");
print("✓ Products collection created: fleximart_nosql.products");
print("");

// Verify data loaded
var count = db.products.countDocuments();
print("Total products in collection: " + count);
print("");


// ============================================
// Operation 2: Basic Query (2 marks)
// ============================================
// Description: Find all products in "Electronics" category with price less than 50000
// Return only: name, price, stock
// ============================================

print("\n" + "=".repeat(70));
print("Operation 2: Basic Query - Electronics Under ₹50,000");
print("-".repeat(70));

// Query using find() with projection
var electronicsUnder50k = db.products.find(
  {
    category: "Electronics",
    price: { $lt: 50000 }
  },
  {
    _id: 0,           // Exclude _id field
    name: 1,          // Include name
    price: 1,         // Include price
    stock: 1          // Include stock
  }
).sort({ price: 1 }); // Sort by price ascending

// Display results
print("Query: { category: 'Electronics', price: { $lt: 50000 } }");
print("Projection: { name: 1, price: 1, stock: 1 }\n");

var count = 0;
electronicsUnder50k.forEach(function(product) {
  count++;
  print(count + ". " + product.name);
  print("   Price: ₹" + product.price.toFixed(2));
  print("   Stock: " + product.stock + " units");
  print("");
});

print("Total products found: " + count);
print("");


// ============================================
// Operation 3: Review Analysis (2 marks)
// ============================================
// Description: Find all products that have average rating >= 4.0
// Use aggregation to calculate average from reviews array
// ============================================

print("\n" + "=".repeat(70));
print("Operation 3: Review Analysis - Products with Average Rating >= 4.0");
print("-".repeat(70));

// Aggregation pipeline to calculate average rating
var highRatedProducts = db.products.aggregate([
  {
    // Stage 1: Unwind the reviews array to process each review separately
    $unwind: "$reviews"
  },
  {
    // Stage 2: Group by product and calculate average rating
    $group: {
      _id: "$_id",
      product_id: { $first: "$product_id" },
      name: { $first: "$name" },
      category: { $first: "$category" },
      price: { $first: "$price" },
      average_rating: { $avg: "$reviews.rating" },
      review_count: { $sum: 1 }
    }
  },
  {
    // Stage 3: Filter products with average rating >= 4.0
    $match: {
      average_rating: { $gte: 4.0 }
    }
  },
  {
    // Stage 4: Sort by average rating descending
    $sort: {
      average_rating: -1,
      review_count: -1
    }
  },
  {
    // Stage 5: Project final fields
    $project: {
      _id: 0,
      product_id: 1,
      name: 1,
      category: 1,
      price: 1,
      average_rating: { $round: ["$average_rating", 2] },
      review_count: 1
    }
  }
]).toArray();

// Display results
print("Aggregation Pipeline:");
print("1. $unwind: Deconstruct reviews array");
print("2. $group: Calculate average rating per product");
print("3. $match: Filter products with rating >= 4.0");
print("4. $sort: Order by rating descending\n");

highRatedProducts.forEach(function(product, index) {
  print((index + 1) + ". " + product.name + " (" + product.category + ")");
  print("   Average Rating: " + product.average_rating + "/5.0 ⭐");
  print("   Total Reviews: " + product.review_count);
  print("   Price: ₹" + product.price.toFixed(2));
  print("");
});

print("Total high-rated products: " + highRatedProducts.length);
print("");


// ============================================
// Operation 4: Update Operation (2 marks)
// ============================================
// Description: Add a new review to product "ELEC001"
// Review: {user: "U999", rating: 4, comment: "Good value", date: ISODate()}
// ============================================

print("\n" + "=".repeat(70));
print("Operation 4: Update Operation - Add Review to ELEC001");
print("-".repeat(70));

// First, show current reviews for ELEC001
print("Before Update:");
var productBefore = db.products.findOne(
  { product_id: "ELEC001" },
  { name: 1, reviews: 1, _id: 0 }
);
print("Product: " + productBefore.name);
print("Current review count: " + productBefore.reviews.length);
print("");

// Add new review using $push operator
var updateResult = db.products.updateOne(
  { product_id: "ELEC001" },
  {
    $push: {
      reviews: {
        user_id: "U999",
        username: "NewCustomer",
        rating: 4,
        comment: "Good value for money!",
        date: new Date().toISOString().split('T')[0] // Current date in YYYY-MM-DD
      }
    }
  }
);

print("Update Operation:");
print("✓ Matched documents: " + updateResult.matchedCount);
print("✓ Modified documents: " + updateResult.modifiedCount);
print("");

// Show updated reviews
print("After Update:");
var productAfter = db.products.findOne(
  { product_id: "ELEC001" },
  { name: 1, reviews: 1, _id: 0 }
);
print("Product: " + productAfter.name);
print("New review count: " + productAfter.reviews.length);
print("\nLatest Review:");
var latestReview = productAfter.reviews[productAfter.reviews.length - 1];
print("  User: " + latestReview.username + " (" + latestReview.user_id + ")");
print("  Rating: " + latestReview.rating + "/5");
print("  Comment: " + latestReview.comment);
print("  Date: " + latestReview.date);
print("");


// ============================================
// Operation 5: Complex Aggregation (3 marks)
// ============================================
// Description: Calculate average price by category
// Return: category, avg_price, product_count
// Sort by avg_price descending
// ============================================

print("\n" + "=".repeat(70));
print("Operation 5: Complex Aggregation - Category Price Analysis");
print("-".repeat(70));

// Aggregation pipeline for category-wise statistics
var categoryStats = db.products.aggregate([
  {
    // Stage 1: Group by category and calculate statistics
    $group: {
      _id: "$category",
      avg_price: { $avg: "$price" },
      product_count: { $sum: 1 },
      min_price: { $min: "$price" },
      max_price: { $max: "$price" },
      total_stock: { $sum: "$stock" }
    }
  },
  {
    // Stage 2: Sort by average price descending
    $sort: {
      avg_price: -1
    }
  },
  {
    // Stage 3: Project and format fields
    $project: {
      _id: 0,
      category: "$_id",
      avg_price: { $round: ["$avg_price", 2] },
      product_count: 1,
      min_price: { $round: ["$min_price", 2] },
      max_price: { $round: ["$max_price", 2] },
      total_stock: 1
    }
  }
]).toArray();

// Display results
print("Aggregation Pipeline:");
print("1. $group: Calculate statistics by category");
print("2. $sort: Order by average price descending");
print("3. $project: Format output fields\n");

print("Category Price Analysis:");
print("-".repeat(70));

categoryStats.forEach(function(category, index) {
  print("\n" + (index + 1) + ". " + category.category.toUpperCase());
  print("   " + "─".repeat(60));
  print("   Average Price:     ₹" + category.avg_price.toLocaleString('en-IN', {minimumFractionDigits: 2}));
  print("   Product Count:     " + category.product_count + " products");
  print("   Price Range:       ₹" + category.min_price.toLocaleString('en-IN') + " - ₹" + category.max_price.toLocaleString('en-IN'));
  print("   Total Stock:       " + category.total_stock + " units");
});

print("\n" + "-".repeat(70));
print("Total categories analyzed: " + categoryStats.length);
print("");


// ============================================
// BONUS OPERATIONS: Additional MongoDB Features
// ============================================

print("\n" + "=".repeat(70));
print("BONUS OPERATIONS - Additional MongoDB Capabilities");
print("=".repeat(70) + "\n");


// --------------------------------------------
// Bonus 1: Text Search on Product Names
// --------------------------------------------
print("Bonus 1: Text Search");
print("-".repeat(70));

// Create text index for search
db.products.createIndex({ name: "text", tags: "text" });

// Search for products containing "Samsung"
var searchResults = db.products.find(
  { $text: { $search: "Samsung" } },
  { name: 1, category: 1, price: 1, _id: 0 }
);

print("Search query: 'Samsung'");
searchResults.forEach(function(product) {
  print("  • " + product.name + " - ₹" + product.price);
});
print("");


// --------------------------------------------
// Bonus 2: Array Query - Find by Tags
// --------------------------------------------
print("Bonus 2: Array Query - Products with '5G' tag");
print("-".repeat(70));

var fiveGProducts = db.products.find(
  { tags: "5G" },
  { name: 1, price: 1, tags: 1, _id: 0 }
);

fiveGProducts.forEach(function(product) {
  print("  • " + product.name);
  print("    Tags: " + product.tags.join(", "));
});
print("");


// --------------------------------------------
// Bonus 3: Nested Object Query - Specifications
// --------------------------------------------
print("Bonus 3: Nested Query - Products with 16GB RAM");
print("-".repeat(70));

var highRamProducts = db.products.find(
  { "specifications.ram": { $regex: /16GB/i } },
  { name: 1, "specifications.ram": 1, price: 1, _id: 0 }
);

highRamProducts.forEach(function(product) {
  print("  • " + product.name);
  print("    RAM: " + product.specifications.ram + " | Price: ₹" + product.price);
});
print("");


// --------------------------------------------
// Bonus 4: Statistical Aggregation
// --------------------------------------------
print("Bonus 4: Overall Statistics");
print("-".repeat(70));

var overallStats = db.products.aggregate([
  {
    $group: {
      _id: null,
      total_products: { $sum: 1 },
      avg_price: { $avg: "$price" },
      total_inventory_value: { $sum: { $multiply: ["$price", "$stock"] } },
      total_stock: { $sum: "$stock" }
    }
  },
  {
    $project: {
      _id: 0,
      total_products: 1,
      avg_price: { $round: ["$avg_price", 2] },
      total_inventory_value: { $round: ["$total_inventory_value", 2] },
      total_stock: 1
    }
  }
]).toArray()[0];

print("Total Products:        " + overallStats.total_products);
print("Average Price:         ₹" + overallStats.avg_price.toLocaleString('en-IN', {minimumFractionDigits: 2}));
print("Total Inventory Value: ₹" + overallStats.total_inventory_value.toLocaleString('en-IN', {minimumFractionDigits: 2}));
print("Total Stock Units:     " + overallStats.total_stock);
print("");


// ============================================
// Create Useful Indexes for Performance
// ============================================
print("\n" + "=".repeat(70));
print("Creating Performance Indexes");
print("-".repeat(70));

db.products.createIndex({ category: 1 });
db.products.createIndex({ price: 1 });
db.products.createIndex({ product_id: 1 }, { unique: true });
db.products.createIndex({ "reviews.rating": 1 });
db.products.createIndex({ tags: 1 });

print("✓ Created index on: category");
print("✓ Created index on: price");
print("✓ Created unique index on: product_id");
print("✓ Created index on: reviews.rating");
print("✓ Created index on: tags");
print("");


// ============================================
// Summary and Verification
// ============================================
print("\n" + "=".repeat(70));
print("OPERATION SUMMARY");
print("=".repeat(70));

print("\n✓ Operation 1: Loaded " + db.products.countDocuments() + " products");
print("✓ Operation 2: Found products in Electronics under ₹50,000");
print("✓ Operation 3: Analyzed product ratings using aggregation");
print("✓ Operation 4: Added new review to ELEC001");
print("✓ Operation 5: Calculated category-wise price statistics");
print("✓ Bonus: Demonstrated text search, array queries, and nested queries");
print("✓ Performance: Created 5 indexes for query optimization");

print("\n" + "=".repeat(70));
print("ALL MONGODB OPERATIONS COMPLETED SUCCESSFULLY!");
print("=".repeat(70) + "\n");

// ============================================
// End of MongoDB Operations Script
// ============================================
