# Mini E-Commerce Product Listing App 

A fully featured **Flutter** e-commerce app built as a task project using modern architecture and best practices.

**All 7 requirements from the task are 100% completed and enhanced.**

##  Task Requirements - Fully Implemented

1. **Product List Page** 
    - Fetches products from `https://fakestoreapi.com/products`
    - Responsive grid with image, title, and price (₹)
    - **Pagination / Load More** implemented (loads in batches with shimmer)
    - Tap to navigate to product details

2. **Product Details Page** 
    - Clean single image display
    - Title, price, expandable description ("...more" → full text)
    - Favorite button overlaid on image

3. **State Management** 
    - Using **BLoC** pattern for clean, scalable logic

4. **Search & Filter** 
    - Modern search bar
    - Category filter dropdown (fetched from API)

5. **Local Caching** 
    - **Hive** used for caching product list and favorites
    - Full offline support: shows cached products when no internet

6. **Error Handling** 
    - Beautiful "No Internet Connection" screen with icon
    - Retry button to reload data

7. **UI/UX** 
    - Shimmer loading placeholders
    - Smooth scrolling with Load More
    - Basic animations (fade, icon transitions, AnimatedOpacity)

## Extra Features Added (Bonus Polish)
- Dedicated **Wishlist screen** (accessible via AppBar heart icon)
- Empty state for wishlist
- Professional design with clean spacing and typography
- Load More simulation for better UX

## Tech Stack
- Flutter
- BLoC (State Management)
- Hive (Local Storage & Favorites)
- http + connectivity_plus
- shimmer (Loading effects)