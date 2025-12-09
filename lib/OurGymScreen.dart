import 'package:flutter/material.dart';
import 'AppColors.dart'; // Import your colors file

// --- PLACEHOLDER ASSET PATHS ---
// Replace these with your actual image paths
const String _trainerJaneAsset = 'assets/images/jane_doe.jpg';
const String _trainerJohnAsset = 'assets/images/john_smith.jpg';
const String _gymBannerAsset = 'assets/images/gym_banner.jpg';


class OurGymScreen extends StatelessWidget {
  const OurGymScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // We use a CustomScrollView to handle the collapsing banner effect shown in the image.
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: <Widget>[
          // 1. App Bar with Back Button and Title (The Hero Image Section)
          SliverAppBar(
            backgroundColor: AppColors.background,
            expandedHeight: 250.0,
            floating: false,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                // Handle back navigation
              },
            ),
            title: const Text(
              'Our Gym',
              style: TextStyle(color: Colors.white),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  // Main Banner Image
                  Image.asset(
                    _gymBannerAsset,
                    fit: BoxFit.cover,
                    color: Colors.black.withOpacity(0.3),
                    colorBlendMode: BlendMode.darken,
                  ),
                  // Paginator dots
                  const Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        _PaginatorDot(isActive: true),
                        _PaginatorDot(isActive: false),
                        _PaginatorDot(isActive: false),
                        _PaginatorDot(isActive: false),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Meet Our Trainers Section and Testimonials (The rest of the screen)
          SliverList(
            delegate: SliverChildListDelegate([
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 24, 16, 16),
                child: Text(
                  'Meet Our Trainers',
                  style: TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Trainer Cards Row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: const <Widget>[
                    _TrainerCard(
                      name: 'Jane Doe',
                      specialty: 'Strength & Conditioning',
                      assetPath: _trainerJaneAsset,
                    ),
                    SizedBox(width: 16),
                    _TrainerCard(
                      name: 'John Smith',
                      specialty: 'Yoga & Flexibility',
                      assetPath: _trainerJohnAsset,
                    ),
                    SizedBox(width: 16),
                  ],
                ),
              ),

              // 3. What Members Say Section
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 32, 16, 16),
                child: Text(
                  'What Members Say',
                  style: TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Testimonials
              const _TestimonialCard(
                quote: '“The best gym I’ve ever been a member of. The trainers are knowledgeable and the community is incredibly supportive. Highly recommend!”',
                author: 'Alex R., Member since 2022',
              ),
              const _TestimonialCard(
                quote: '“Fantastic facilities and a wide range of classes. I’ve achieved fitness goals I never thought possible thanks to their expert guidance.”',
                author: 'Maria S., Member since 2021',
              ),
              const _TestimonialCard(
                quote: '“A clean, modern, and motivating environment to work out in. The staff are always friendly and willing to help. It feels like a second home.”',
                author: 'Ben C., Member since 2023',
              ),
              const SizedBox(height: 32),
            ]),
          ),
        ],
      ),
    );
  }
}

// --- WIDGET COMPONENTS (PaginatorDot, TrainerCard, TestimonialCard) ---
// (The helper widgets are kept here for completeness and separation)

class _PaginatorDot extends StatelessWidget {
  final bool isActive;
  const _PaginatorDot({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4.0),
      width: 8.0,
      height: 8.0,
      decoration: BoxDecoration(
        color: isActive ? Colors.white : const Color(0xFF6B6B6B).withOpacity(0.5),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _TrainerCard extends StatelessWidget {
  final String name;
  final String specialty;
  final String assetPath;

  const _TrainerCard({
    required this.name,
    required this.specialty,
    required this.assetPath,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: Image.asset(
              assetPath,
              width: 180,
              height: 180,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            specialty,
            style: const TextStyle(
              color: Color(0xFF6B6B6B), // textGrey placeholder
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  final String quote;
  final String author;

  const _TestimonialCard({
    required this.quote,
    required this.author,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1C),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            '”',
            style: TextStyle(
              color: Color(0xFFFFC000), // primaryYellow placeholder
              fontSize: 48,
              height: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            quote,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '— $author',
            style: const TextStyle(
              color: Color(0xFF6B6B6B), // textGrey placeholder
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}