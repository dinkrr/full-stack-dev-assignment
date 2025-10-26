# UI/UX Design & Mockups - Campus Voice

## 🎨 Design Philosophy

Campus Voice adopts a Twitter/X-inspired design language to create a familiar, engaging, and modern user experience that resonates with college students.

## 🌙 Design System

### Color Palette
```css
/* Primary Colors */
--black: #000000;           /* Background */
--twitter-blue: #1d9bf0;    /* Primary accent */
--white: #ffffff;           /* Text */

/* Secondary Colors */
--gray-900: #16181c;        /* Card backgrounds */
--gray-800: #2f3336;        /* Borders */
--gray-700: #3e4042;        /* Hover states */
--gray-600: #8b949e;        /* Secondary text */

/* Status Colors */
--green: #00ba7c;           /* Success/Low priority */
--yellow: #ffd400;          /* Warning/Medium priority */
--orange: #ff7a00;          /* High priority */
--red: #f91880;             /* Error/Critical priority */
```

### Typography
```css
/* Font Stack */
font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;

/* Text Sizes */
--text-xs: 12px;    /* Timestamps, metadata */
--text-sm: 14px;    /* Body text */
--text-base: 16px;  /* Default */
--text-lg: 18px;    /* Headings */
--text-xl: 20px;    /* Page titles */
--text-2xl: 24px;   /* Large headings */
```

### Spacing System
```css
/* Spacing Scale (4px base) */
--space-1: 4px;     /* xs */
--space-2: 8px;     /* sm */
--space-3: 12px;    /* md */
--space-4: 16px;    /* lg */
--space-5: 20px;    /* xl */
--space-6: 24px;    /* 2xl */
--space-8: 32px;    /* 3xl */
```

## 📱 Layout Structure

### Overall Layout
```
┌─────────────────────────────────────────────────────┐
│                   Header Bar                        │
├──────────────┬──────────────────────┬───────────────┤
│              │                      │               │
│   Sidebar    │    Main Content      │   (Future:    │
│              │                      │   Trending)   │
│              │                      │               │
│   ⭐ Reviews  │  ┌─────────────────┐ │               │
│   📢 Complain │  │   Tweet-style   │ │               │
│   👤 Profile  │  │     Cards       │ │               │
│              │  │                 │ │               │
│              │  └─────────────────┘ │               │
│              │                      │               │
└──────────────┴──────────────────────┴───────────────┘
```

## 🧩 Component Design

### 1. Tweet-Style Cards

#### Review Card
```
┌─────────────────────────────────────────────┐
│ 👤 John Doe          @johndoe    • 2h       │
│                                             │
│ Amazing library facilities! ⭐⭐⭐⭐⭐        │
│                                             │
│ The new library has excellent study spaces  │
│ and fast WiFi. Highly recommend the quiet  │
│ zones on the 3rd floor.                    │
│                                             │
│ 📚 Library • 💬 12 • 🔄 3 • ❤️ 45          │
└─────────────────────────────────────────────┘
```

#### Complaint Card
```
┌─────────────────────────────────────────────┐
│ 👤 Jane Smith        @janesmith  • 1d       │
│                                             │
│ Broken AC in Hostel Block A 🔴 CRITICAL     │
│                      📝 OPEN               │
│                                             │
│ The air conditioning has been broken for    │
│ 3 days. Students are struggling with the   │
│ heat, especially during study hours.        │
│                                             │
│ 🏠 Accommodation • 📞 Contact Admin         │
└─────────────────────────────────────────────┘
```

### 2. Navigation Sidebar

```
┌─────────────────┐
│                 │
│ 🎓 Campus Voice │
│                 │
│ ⭐ Reviews       │
│ 📢 Complaints   │
│ 👤 Profile      │
│                 │
│ ────────────── │
│                 │
│ 🌙 Dark Mode    │
│ ⚙️ Settings     │
│                 │
└─────────────────┘
```

### 3. Form Components

#### Review Compose Form
```
┌─────────────────────────────────────────────┐
│ What's your review? 📝                      │
│                                             │
│ ┌─────────────────────────────────────────┐ │
│ │ Title: Amazing library experience       │ │
│ └─────────────────────────────────────────┘ │
│                                             │
│ ┌─────────────────────────────────────────┐ │
│ │ The new library has excellent...        │ │
│ │                                         │ │
│ │                                         │ │
│ └─────────────────────────────────────────┘ │
│                                             │
│ Rating: ⭐⭐⭐⭐⭐                           │
│ Category: 📚 Library ▼                     │
│                                             │
│              [ Tweet Review ]               │
└─────────────────────────────────────────────┘
```

#### Complaint Compose Modal
```
┌─────────────────────────────────────────────┐
│ Report an Issue 📢                    ✕    │
│                                             │
│ ┌─────────────────────────────────────────┐ │
│ │ Title: Broken AC in hostel              │ │
│ └─────────────────────────────────────────┘ │
│                                             │
│ ┌─────────────────────────────────────────┐ │
│ │ Description...                          │ │
│ │                                         │ │
│ └─────────────────────────────────────────┘ │
│                                             │
│ Priority:   🔴 Critical ▼                   │
│ Category:   🏠 Accommodation ▼              │
│                                             │
│        [ Cancel ]    [ Submit Complaint ]  │
└─────────────────────────────────────────────┘
```

### 4. Profile Page

```
┌─────────────────────────────────────────────┐
│ ┌─────────────────────────────────────────┐ │
│ │        Cover Photo/Banner Area          │ │
│ └─────────────────────────────────────────┘ │
│                                             │
│   👤 Large Avatar                          │
│                                             │
│   John Doe                         [Edit]   │
│   @johndoe                                  │
│   Computer Science • 3rd Year               │
│   📍 Campus Resident                        │
│   🗓️ Joined October 2023                    │
│                                             │
│   Bio: Passionate about tech and campus     │
│   improvements...                           │
│                                             │
│   📊 15 Reviews • 3 Complaints • 45 Karma   │
│                                             │
│ ────────────────────────────────────────── │
│                                             │
│   Recent Activity (Reviews & Complaints)    │
│                                             │
└─────────────────────────────────────────────┘
```

## 📐 Responsive Design

### Breakpoints
```css
/* Mobile First Approach */
--mobile: 480px;        /* Small phones */
--tablet: 768px;        /* Tablets */
--desktop: 1024px;      /* Small laptops */
--large: 1440px;        /* Large screens */
```

### Mobile Layout (< 768px)
```
┌─────────────────┐
│   Header Bar    │
│ 🍔 Campus Voice │
├─────────────────┤
│                 │
│  Tweet Cards    │
│  (Full Width)   │
│                 │
│  ┌─────────────┐│
│  │   Card 1    ││
│  └─────────────┘│
│                 │
│  ┌─────────────┐│
│  │   Card 2    ││
│  └─────────────┘│
│                 │
└─────────────────┘

Bottom Tab Navigation:
⭐ Reviews | 📢 Complaints | 👤 Profile
```

### Tablet Layout (768px - 1024px)
```
┌─────────────────────────────┐
│        Header Bar           │
├──────────┬──────────────────┤
│ Sidebar  │   Main Content   │
│ (Fixed)  │  (Fluid Width)   │
│          │                  │
│ ⭐ Reviews│  ┌─────────────┐ │
│ 📢 Compla │  │   Card 1    │ │
│ 👤 Profil │  └─────────────┘ │
│          │                  │
│          │  ┌─────────────┐ │
│          │  │   Card 2    │ │
│          │  └─────────────┘ │
└──────────┴──────────────────┘
```

## 🎯 User Experience Guidelines

### 1. Interaction Patterns

#### Hover States
- Subtle background color change
- Scale transform (1.02x)
- Border color changes
- Icon color changes

#### Loading States
- Skeleton screens for cards
- Spinner for form submissions
- Progress indicators for uploads
- Shimmer effects for images

#### Error States
- Clear error messages
- Red border highlighting
- Icon indicators
- Helpful suggestions

### 2. Micro-interactions

#### Like/Heart Animation
```css
.heart-animation {
  transform: scale(1.2);
  color: #f91880;
  transition: all 0.2s ease;
}
```

#### Card Hover Effect
```css
.tweet-card:hover {
  background-color: rgba(255, 255, 255, 0.03);
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}
```

#### Button Press Effect
```css
.button:active {
  transform: scale(0.98);
  transition: transform 0.1s ease;
}
```

### 3. Accessibility Features

#### Color Contrast
- Text contrast ratio > 4.5:1
- Interactive elements > 3:1
- Color blind friendly palette

#### Keyboard Navigation
- Tab order logical
- Focus indicators visible
- Keyboard shortcuts available

#### Screen Reader Support
- Semantic HTML elements
- ARIA labels where needed
- Image alt text provided

## 🎨 Visual Assets

### Icons
- Emoji-based icons for fun factor
- SVG icons for scalability
- Consistent 24px size
- 2px stroke width

### Images
- Profile pictures: 40px circles
- Lazy loading implementation
- Placeholder avatars with initials
- WebP format with fallbacks

### Animations
- 300ms duration for transitions
- Ease-out timing function
- Respect user motion preferences
- Performance optimized

## 📱 Platform Considerations

### iOS Safari
- Safe area insets
- Momentum scrolling
- Touch callout disabled
- Viewport meta tag

### Android Chrome
- Material Design hints
- Pull-to-refresh disabled
- Focus handling
- Back button behavior

### Desktop Browsers
- Hover state support
- Right-click context menus
- Keyboard shortcuts
- Window resize handling

---

**Note**: All designs should be implemented mobile-first with progressive enhancement for larger screens.