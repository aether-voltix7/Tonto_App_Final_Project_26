import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; 
import 'package:audioplayers/audioplayers.dart'; // --- ADDED: Audio Player Import ---
import '../models/data_models.dart';
import 'cart_page.dart';
import 'checkout_page.dart';

class ProductDetailPage extends StatefulWidget {
  final int id;
  final String name;
  final double price;
  final String description;
  final String image;
  final double rating;       
  final int sales;      

  const ProductDetailPage({
    super.key,
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.image,
    required this.rating,       
    required this.sales,   
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int? _selectedColorIndex; 
  int? _selectedSizeIndex;

  int _quantity = 1;

  // Supabase & Audio Clients
  final _supabase = Supabase.instance.client;
  final AudioPlayer _audioPlayer = AudioPlayer(); // --- ADDED: Audio Player Instance ---
  
  bool _isLoading = false;
  bool _isFavorite = false;

  final List<String> _sizes = ['XS', 'S', 'M', 'L', 'XL', '2XL'];
  final List<Color> _circleColors = [
    const Color(0xFF2D3238), 
    const Color(0xFFD5D5D5), 
    const Color(0xFF383E46), 
    const Color(0xFF1A1D21)
  ];

  String _activeTab = 'Description'; 

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
  }

  @override
  void dispose() {
    _audioPlayer.dispose(); // --- ADDED: Clean up audio player when page closes ---
    super.dispose();
  }

  Future<void> _checkIfFavorite() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      final response = await _supabase
          .from('favorites')
          .select()
          .eq('user_id', user.id)
          .eq('product_id', widget.id)
          .maybeSingle(); 

      if (mounted && response != null) {
        setState(() {
          _isFavorite = true;
        });
      }
    } catch (e) {
      debugPrint('Error checking favorite status: $e');
    }
  }

// --- FIXED: Validation Popup ---
  void _showValidationDialog(String message) {
    // Safely stop and play the sound in the background!
    () async {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('sounds/error.mp3'));
    }();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Center(
            child: Container(
              width: 250,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: const Color(0xFF383E46),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 50, height: 50,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Center(child: Text('!', style: TextStyle(color: Color(0xFF383E46), fontSize: 28, fontWeight: FontWeight.bold))),
                  ),
                  const SizedBox(height: 16),
                  const Text('Oops!', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 14)),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 120, height: 40,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF383E46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                      child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  // --- STATUS POPUP ---
// --- 2. PASTE THESE TWO NEW FUNCTIONS ---
  
  // NEW: SLIDING BOTTOM SHEET
  void _showVariantBottomSheet({required bool isBuyNow}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20, right: 20, top: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: widget.image.isNotEmpty 
                          ? Image.network(widget.image, width: 90, height: 90, fit: BoxFit.cover)
                          : Container(width: 90, height: 90, color: Colors.grey[300]),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('₱ ${widget.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF383E46))),
                            const SizedBox(height: 4),
                            Text('Stock: 50', style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.black54),
                        onPressed: () => Navigator.pop(context),
                      )
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Color Selection
                  const Text('Color', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(4, (index) {
                      bool isSelected = _selectedColorIndex == index;
                      Color currentColor = _circleColors[index]; 
                      Color borderColor = currentColor.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;  
                      
                      return GestureDetector(
                        onTap: () { 
                          setModalState(() { _selectedColorIndex = index; }); 
                          setState(() { _selectedColorIndex = index; }); 
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 16),
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: currentColor,
                            shape: BoxShape.circle,
                            border: isSelected ? Border.all(color: borderColor, width: 3) : null,
                            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),

                  // Size Selection
                  const Text('Size', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12, runSpacing: 12,
                    children: _sizes.map((size) {
                      int idx = _sizes.indexOf(size);
                      bool isSelected = _selectedSizeIndex == idx;
                      return GestureDetector(
                        onTap: () { 
                          setModalState(() { _selectedSizeIndex = idx; });
                          setState(() { _selectedSizeIndex = idx; }); 
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF383E46) : const Color(0xFFE2E2E2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(size, style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  const Divider(color: Colors.black12, thickness: 1),
                  const SizedBox(height: 12),

                  // Quantity Selection
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Quantity', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF383E46), size: 28),
                            onPressed: () {
                              if (_quantity > 1) {
                                // FIXED: Do the math exactly ONCE here
                                _quantity--; 
                                // Then update both the popup and the background screen
                                setModalState(() {}); 
                                setState(() {});
                              }
                            },
                          ),
                          SizedBox(
                            width: 30,
                            child: Text('$_quantity', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF383E46), size: 28),
                            onPressed: () {
                             _quantity++; 
                              // Then update both the popup and the background screen
                              setModalState(() {}); 
                              setState(() {});
                            },
                          ),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Confirm Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // Close the sheet
                        _executeCartAction(isBuyNow: isBuyNow); // Run the actual logic
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF383E46),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 4,
                      ),
                      child: Text(isBuyNow ? 'Buy Now' : 'Add to Cart', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // UPDATED: Cart/Checkout Execution Logic
  Future<void> _executeCartAction({required bool isBuyNow}) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please log in first!')));
      return;
    }

    if (_selectedColorIndex == null) {
      _showValidationDialog('Please select a color variant');
      return;
    }
    if (_selectedSizeIndex == null) {
      _showValidationDialog('Please select a shirt size');
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (isBuyNow) {
        if (mounted) {
          final buyNowItem = CartItem(
            id: DateTime.now().millisecondsSinceEpoch, 
            name: widget.name,
            imagePath: widget.image, 
            price: widget.price,
            quantity: _quantity, // Tracks the quantity selected in popup
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CheckoutPage(checkoutItems: [buyNowItem]),
            ),
          );
        }
      } else {
        await _supabase.from('cart_items').insert({
          'user_id': user.id,
          'product_id': widget.id,
          'quantity': _quantity, // Tracks the quantity selected in popup
          'size': _sizes[_selectedSizeIndex!],
          'color_index': _selectedColorIndex,
        });
        
        if (mounted) {
          () async {
            await _audioPlayer.stop();
            await _audioPlayer.play(AssetSource('sounds/cart.mp3'));
          }();
          _showStatusPopup(context, 'Item added to Cart', Icons.check);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to process item or already in cart!')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- SUPABASE: ADD TO CART ---
  // --- FIXED: ADD TO CART vs BUY NOW LOGIC ---
  Future<void> _addToCart({bool isBuyNow = false}) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please log in first!')));
      return;
    }

    if (_selectedColorIndex == null) {
      _showValidationDialog('Please select a color variant');
      return;
    }
    
    if (_selectedSizeIndex == null) {
      _showValidationDialog('Please select a shirt size');
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (isBuyNow) {
        // --- 1. BUY NOW LOGIC: Do NOT save to DB! Just navigate to checkout. ---
        if (mounted) {
          final buyNowItem = CartItem(
            id: DateTime.now().millisecondsSinceEpoch, 
            name: widget.name,
            imagePath: widget.image, 
            price: widget.price,
            quantity: 1,
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CheckoutPage(checkoutItems: [buyNowItem]),
            ),
          );
        }
      } else {
        // --- 2. ADD TO CART LOGIC: Save to DB, play sound, show popup! ---
        await _supabase.from('cart_items').insert({
          'user_id': user.id,
          'product_id': widget.id,
          'quantity': 1,
          'size': _sizes[_selectedSizeIndex!],
          'color_index': _selectedColorIndex,
        });
        
        if (mounted) {
          // Safe background audio playback
          () async {
            await _audioPlayer.stop();
            await _audioPlayer.play(AssetSource('sounds/cart.mp3'));
          }();
          
          _showStatusPopup(context, 'Item added to Cart', Icons.check);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to process item or already in cart!')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
  // --- SUPABASE: TOGGLE FAVORITES ---
  Future<void> _toggleFavorite() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please log in first!')));
      return;
    }

    final bool wasFavorite = _isFavorite;
    setState(() {
      _isFavorite = !_isFavorite;
    });

    try {
      if (wasFavorite) {
        // Remove from favorites
        await _supabase
            .from('favorites')
            .delete()
            .eq('user_id', user.id)
            .eq('product_id', widget.id);
            
        if (mounted) {
          _showStatusPopup(context, 'Item removed from Favorites', Icons.favorite_border);
        }
      } else {
        // Add to favorites
        await _supabase.from('favorites').insert({
          'user_id': user.id,
          'product_id': widget.id,
        });
        
        if (mounted) {
          // --- ADDED: Play Favorite Sound! ---
          _audioPlayer.play(AssetSource('sounds/fave.mp3'));
          _showStatusPopup(context, 'Item added to Favorites', Icons.check);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isFavorite = wasFavorite;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update favorites.')));
      }
    }
  }

  Widget _buildTabButton(String tabName) {
    bool isSelected = _activeTab == tabName;
    const darkThemeColor = Color(0xFF2D3238);

    return GestureDetector(
      onTap: () {
        setState(() {
          _activeTab = tabName; 
        });
      },
      child: Column(
        children: [
          Text(
            tabName,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: darkThemeColor,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 2,
            width: isSelected ? 80 : 0, 
            color: isSelected ? darkThemeColor : Colors.transparent,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const darkThemeColor = Color(0xFF2D3238);
    const cardColor = Color(0xFFD5D5D5);

    BoxDecoration getVariantDecoration(bool isSelected) {
      return BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(8),
        border: isSelected 
            ? Border.all(color: Colors.black, width: 2)
            : null,
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: darkThemeColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const TextField(
            decoration: InputDecoration(
              hintText: 'Search Product',
              prefixIcon: Icon(Icons.search, color: Colors.black54),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Image.asset('assets/icons/cart.png', width: 24, height: 24, color: Colors.white),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const CartPage()));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- 1. Top Image Gallery ---
            Container(
              height: 300, 
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFD5D5D5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: widget.image.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        widget.image,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.image_not_supported, 
                          size: 80, 
                          color: Colors.grey
                        ),
                      ),
                    )
                  : const Icon(Icons.image, size: 80, color: Colors.black),
            ),

            // --- 2. Product Name & Price ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded( 
                  child: Text(
                    widget.name, 
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    maxLines: 2, 
                    overflow: TextOverflow.ellipsis, 
                  ),
                ),
                const SizedBox(width: 16), 
                Text(
                  'P ${widget.price.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),

            // --- 3. Color Variants ---
           Row(
              children: List.generate(4, (index) {
                bool isSelected = _selectedColorIndex == index;
                Color currentColor = _circleColors[index]; 
                
                Color borderColor = currentColor.computeLuminance() > 0.5 
                    ? Colors.black87 
                    : Colors.white;  

                return GestureDetector(
                  onTap: () { setState(() { _selectedColorIndex = index; }); },
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: currentColor,
                        shape: BoxShape.circle,
                        border: isSelected ? Border.all(color: borderColor, width: 5) : null,
                        boxShadow: [
                           BoxShadow(color: Colors.black.withOpacity(1), blurRadius: 4, offset: const Offset(0, 2))
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),

            // --- 4. Size Selector ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Size',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    Text(
                      '${widget.sales} Sold', 
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.star, color: Colors.amber, size: 18),
                    Text(
                      ' ${widget.rating.toStringAsFixed(1)}', 
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _sizes.map((size) {
                bool isSelected = _selectedSizeIndex == _sizes.indexOf(size);
                return GestureDetector(
                  onTap: () { setState(() { _selectedSizeIndex = _sizes.indexOf(size); }); },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: getVariantDecoration(isSelected), 
                    child: Text(
                      size, 
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 30),

            // --- 5. Switchable Tabs Row ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTabButton('Description'), 
                _buildTabButton('Reviews'), 
              ],
            ),
            const SizedBox(height: 20),

            // --- 6. Conditional Tab Content Area ---
            if (_activeTab == 'Description') ...[
              Text(
                widget.description, 
                style: const TextStyle(height: 1.5), 
              ),
            ] else ...[
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 2,
                itemBuilder: (context, index) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.account_circle, size: 40),
                            SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Username', style: TextStyle(fontWeight: FontWeight.bold)),
                                Text('9.8 *'),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed sit amet odio at nisl iaculis aliquam.',
                          style: TextStyle(color: Colors.black87),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 100), 
          ],
        ),
      ),

      // --- Bottom Bar Button Section ---
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 60, height: 50,
              child: ElevatedButton(
                onPressed: _toggleFavorite, 
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF383E46),
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: EdgeInsets.zero,
                ),
                child: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border, 
                  color: _isFavorite ? Colors.redAccent : Colors.white, 
                  size: 28
                ),
              ),
            ),
            SizedBox(
              width: 60, height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : () => _showVariantBottomSheet(isBuyNow: false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF383E46),
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: EdgeInsets.zero,
                ),
                child: _isLoading 
                    ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.shopping_cart, color: Colors.white, size: 28),
              ),
            ),
            SizedBox(
              width: 180, height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : () => _showVariantBottomSheet(isBuyNow: true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF383E46),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                ),
                child: const Text('Buy Now', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }


  // --- MISSING STATUS POPUP FUNCTION ---
  void _showStatusPopup(BuildContext context, String message, IconData icon) {
    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (BuildContext dialogContext) {
        // Auto-close the popup after 1.5 seconds
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (dialogContext.mounted) {
            Navigator.pop(dialogContext);
          }
        });

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Center(
            child: Container(
              width: 250,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: const Color(0xFF383E46),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: Colors.black, size: 40),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}