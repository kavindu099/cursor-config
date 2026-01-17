# Next.js Best Practices - Base Rules

These rules apply to all Next.js projects regardless of architecture.

## Project Type Declaration

**IMPORTANT:** This file should be combined with either:
- `monolithic-rules.md` for Next.js + Database projects
- `separated-rules.md` for Next.js Frontend with external backend

## Server vs Client Components

- ALWAYS use Server Components by default. Only add 'use client' when absolutely necessary
- Use 'use client' ONLY for: event handlers, React hooks (useState, useEffect), browser APIs, or third-party libraries requiring client-side
- NEVER make entire pages client-side just for one interactive element - compose Server and Client components properly
- Pass Server Components as children/props to Client Components to avoid unnecessary client bundles
- Keep Server Components at the highest possible level in component tree

## Data Fetching in Components

- Fetch data directly in Server Components using async/await
- ALWAYS fetch data in parallel using `Promise.all()` when requests are independent
- NEVER create request waterfalls - identify dependencies and parallelize aggressively
- Use TanStack Query (React Query) for client-side data fetching
- NEVER fetch data in useEffect - use React Query or Server Components

## Caching Strategy

- Use `fetch()` with `next: { revalidate: X }` for time-based cache invalidation
- Use `next: { tags: ['tag-name'] }` for on-demand revalidation via `revalidateTag()`
- Use `unstable_cache` for non-fetch data that needs caching
- Use React `cache()` for request-level deduplication
- Implement ISR for semi-static content, dynamic for user-specific data

## Performance Optimization

### Images
- ALWAYS use Next.js `<Image>` component, never `<img>` tags
- Define explicit width and height to prevent layout shift
- Use `priority` prop for above-fold images (LCP optimization)
- Use `loading="lazy"` for below-fold images
- Implement responsive `sizes` prop: `sizes="(max-width: 768px) 100vw, (max-width: 1200px) 50vw, 33vw"`
- Host images on CDN with proper cache headers

### Code Splitting
- Use `dynamic()` from 'next/dynamic' for heavy components (modals, charts, rich text editors, maps)
- Set `ssr: false` for components with browser-only dependencies
- Lazy load third-party scripts using `next/script` with appropriate strategy
- NEVER import heavy libraries at the top level of client components
- Monitor bundle size with `@next/bundle-analyzer`

Example:
```typescript
import dynamic from 'next/dynamic';

const HeavyChart = dynamic(() => import('@/components/heavy-chart'), {
  loading: () => <ChartSkeleton />,
  ssr: false
});
```

### Fonts
- ALWAYS use `next/font` for Google Fonts or local fonts
- Set `display: 'swap'` to prevent invisible text during load
- Preload critical fonts with `preload: true`
- Define fallback fonts for font loading failures
- Use CSS variables for font families

Example:
```typescript
import { Inter } from 'next/font/google';

const inter = Inter({
  subsets: ['latin'],
  display: 'swap',
  variable: '--font-inter',
});
```

### Streaming & Suspense
- Wrap slow-loading components in `<Suspense>` boundaries
- Provide meaningful loading states with skeleton components
- Stream independent sections of the page separately
- Use `loading.tsx` for route-level loading states
- Place Suspense boundaries strategically

## State Management

### Server State (API Data)
- Use TanStack Query (React Query) for all client-side server state
- Configure global defaults for staleTime, cacheTime, retry logic
- Use `useMutation` with `onSuccess` to invalidate related queries
- Implement optimistic updates for better UX
- NEVER use useState for data from APIs

Setup:
```typescript
// lib/query-client.ts
import { QueryClient } from '@tanstack/react-query';

export const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 60 * 1000,
      cacheTime: 5 * 60 * 1000,
      refetchOnWindowFocus: false,
      retry: 1,
    },
  },
});
```

### Client State
- Use Zustand for lightweight global client state (UI state, theme, preferences)
- Use `persist` middleware for state that should survive refreshes
- Use `devtools` middleware in development
- Keep stores focused and separated by domain (ui-store, cart-store, etc.)
- NEVER put server data in Zustand - use React Query instead

Example:
```typescript
import { create } from 'zustand';

interface UIState {
  sidebarOpen: boolean;
  toggleSidebar: () => void;
}

export const useUIStore = create<UIState>((set) => ({
  sidebarOpen: true,
  toggleSidebar: () => set((state) => ({ sidebarOpen: !state.sidebarOpen })),
}));
```

### URL State
- Use URL search params for filters, pagination, sorting, tabs
- Make all shareable/bookmarkable state live in the URL
- Create type-safe hooks for URL state management
- NEVER store filter state in localStorage when it should be shareable

### Form State
- Use React Hook Form for all forms
- Use `zodResolver` with Zod schemas for validation
- Set `mode: 'onBlur'` or `mode: 'onChange'` based on UX needs
- Display validation errors from `formState.errors`
- Implement proper loading and disabled states during submission

Example:
```typescript
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';

const form = useForm({
  resolver: zodResolver(FormSchema),
  defaultValues: { name: '', email: '' },
});
```

## Type Safety & Validation

### TypeScript
- Enable strict mode in tsconfig.json
- NEVER use `any` - use `unknown` and type guards instead
- Define types for all API responses and props
- Use `type` for object shapes, `interface` for extendable contracts
- Export types alongside components for reusability

### Zod Schemas
- Define Zod schemas for ALL API inputs and form data
- Place schemas in `lib/schemas/` organized by domain
- Use `z.infer<typeof Schema>` to generate TypeScript types
- Create separate schemas for Create/Update/Response using `.omit()`, `.partial()`, `.pick()`
- Validate all inputs before processing

Example:
```typescript
// lib/schemas/product.ts
import { z } from 'zod';

export const ProductSchema = z.object({
  id: z.string().uuid(),
  name: z.string().min(1).max(100),
  price: z.number().positive(),
  category: z.enum(['electronics', 'clothing', 'books']),
});

export const CreateProductSchema = ProductSchema.omit({ id: true });
export type Product = z.infer<typeof ProductSchema>;
export type CreateProduct = z.infer<typeof CreateProductSchema>;
```

## Component Architecture

### Component Design
- Keep components small and focused (< 200 lines)
- One component per file
- Extract complex logic into custom hooks
- Use composition over configuration
- Components should be pure presentation layers

### Component Structure
```typescript
// 1. Imports
import { type ReactNode } from 'react';

// 2. Types
interface ComponentProps {
  title: string;
  children: ReactNode;
}

// 3. Component
export function Component({ title, children }: ComponentProps) {
  // Hooks first
  // Event handlers
  // Render logic
  return <div>{children}</div>;
}
```

### Naming Conventions
- PascalCase for components: `UserProfile.tsx`
- camelCase for functions and variables
- Prefix custom hooks with `use`: `useUser`, `useDebounce`
- Prefix event handlers with `handle`: `handleSubmit`, `handleClick`
- Name files exactly as the component: `UserProfile.tsx` exports `UserProfile`

## Error Handling & Loading States

### Error Boundaries
- Implement `error.tsx` at route level for error handling
- Create reusable error boundary components for specific sections
- Log errors with context (user ID, route, timestamp, stack trace)
- Show user-friendly error messages to users
- Provide recovery actions (retry buttons, navigation options)

Example:
```typescript
// app/dashboard/error.tsx
'use client';

export default function Error({
  error,
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  return (
    <div>
      <h2>Something went wrong!</h2>
      <button onClick={() => reset()}>Try again</button>
    </div>
  );
}
```

### Loading States
- Use `loading.tsx` for route-level loading UI
- Implement skeleton screens for better perceived performance
- Show loading indicators for async actions
- Disable buttons during form submission
- Use Suspense boundaries strategically for sections

### Not Found Handling
- Implement `not-found.tsx` for custom 404 pages
- Use `notFound()` function for programmatic 404s
- Provide helpful navigation options on 404 pages

## Security Best Practices

- NEVER commit API keys, secrets, or credentials to git
- Use environment variables for all configuration
- Prefix client-side env vars with `NEXT_PUBLIC_`
- Validate all environment variables at startup with Zod
- Sanitize user input, especially rich text content
- Implement CSRF protection for mutations
- Use `httpOnly` cookies for authentication tokens
- Set proper Content Security Policy (CSP) headers
- Keep dependencies updated with `npm audit` regularly

## Accessibility (A11y)

### Core Requirements
- Use semantic HTML elements (header, nav, main, footer, article, section)
- Implement proper heading hierarchy (h1 → h2 → h3)
- Add ARIA labels where needed (aria-label, aria-describedby, aria-labelledby)
- Ensure keyboard navigation works (tab order, enter/space for actions)
- Test with screen readers (NVDA, JAWS, VoiceOver)
- Maintain sufficient color contrast (WCAG AA: 4.5:1 for normal text, 3:1 for large text)
- Add descriptive alt text to all images
- Make all interactive elements focusable and keyboard accessible
- NEVER remove focus outlines without providing visible alternatives

### Focus Management
- Trap focus in modals and dialogs
- Return focus to trigger element after modal close
- Provide skip links for keyboard users
- Use visible focus indicators (outline, ring, etc.)

## SEO & Meta Tags

### Next.js Metadata API
- Use Metadata API for all pages (not React Helmet or next/head)
- Generate dynamic metadata for dynamic routes
- Include Open Graph tags for social media sharing
- Set canonical URLs to prevent duplicate content issues
- Create and maintain XML sitemap (use next-sitemap)
- Implement structured data with JSON-LD for rich results

Example:
```typescript
// app/products/[id]/page.tsx
import { Metadata } from 'next';

export async function generateMetadata({ params }): Promise<Metadata> {
  const product = await getProduct(params.id);
  
  return {
    title: product.name,
    description: product.description,
    openGraph: {
      title: product.name,
      description: product.description,
      images: [product.image],
    },
  };
}
```

### SEO Best Practices
- Unique, descriptive title for each page (50-60 characters)
- Compelling meta descriptions (150-160 characters)
- Proper heading structure (only one h1 per page)
- Use semantic HTML for better crawling
- Implement internal linking strategy
- Ensure fast page load times (Core Web Vitals)

## Testing Strategy

### Unit Tests
- Test utility functions and custom hooks
- Use Jest + React Testing Library
- Test behavior, not implementation details
- Mock external dependencies and API calls
- Aim for >80% coverage on critical business logic

### Component Tests
- Test user interactions (clicks, form submissions)
- Test different component states (loading, error, success)
- Test form validation and error messages
- Test accessibility features (keyboard navigation, ARIA)
- Use proper queries (getByRole, getByLabelText over getByTestId)

### E2E Tests
- Use Playwright for end-to-end testing
- Test critical user journeys (signup, checkout, key workflows)
- Test authentication and authorization flows
- Test across different browsers and devices
- Run E2E tests in CI pipeline before deployment

## Build & Bundle Optimization

### Import Optimization
- Use named imports over default when possible for better tree-shaking
- Avoid barrel exports (index.ts re-exporting everything)
- Import only what you need from libraries: `import { map } from 'lodash-es'`
- Use `import type` for TypeScript-only imports
- Analyze bundle regularly with `@next/bundle-analyzer`

### Environment Variables
- Use `.env.local` for local development (gitignored)
- Use `.env.production` for production
- Validate all env vars at startup with Zod schema
- Document required env vars in README or .env.example
- NEVER commit .env files to version control

### Build Configuration
```javascript
// next.config.js
const nextConfig = {
  images: {
    domains: ['your-cdn.com'],
    formats: ['image/avif', 'image/webp'],
  },
  experimental: {
    optimizePackageImports: ['lodash-es', 'date-fns'],
  },
};
```

## Performance Monitoring

### Core Web Vitals
- Monitor LCP (Largest Contentful Paint) - target < 2.5s
- Monitor FID (First Input Delay) - target < 100ms  
- Monitor CLS (Cumulative Layout Shift) - target < 0.1
- Use Web Vitals API for real user monitoring
- Track metrics in production with analytics

### Performance Checklist
- [ ] All images use `<Image>` component with proper sizing
- [ ] Above-fold images have `priority` prop
- [ ] Fonts optimized with `next/font`
- [ ] Heavy components lazy loaded with `dynamic()`
- [ ] API calls parallelized where possible
- [ ] Bundle size monitored and within acceptable limits
- [ ] No console errors or warnings in production
- [ ] Lighthouse performance score 90+

## Code Quality

### Linting & Formatting
- Use ESLint with `next/core-web-vitals` configuration
- Use Prettier for consistent code formatting
- Run linters in pre-commit hooks (husky + lint-staged)
- Configure editor to format on save
- NEVER commit code with linting errors
- Address all TypeScript errors before committing

### Code Review Standards
- Keep pull requests small and focused (< 400 lines changed)
- Review for performance implications (bundle size, re-renders)
- Check accessibility compliance
- Verify TypeScript types are properly defined
- Look for code duplication opportunities for refactoring
- Ensure tests cover new functionality

## Styling

### CSS Strategy
- Use Tailwind CSS for utility-first styling
- Use CSS modules for component-specific complex styles
- Define design tokens in `tailwind.config.js`
- Use CSS variables for dynamic theming
- Avoid inline styles unless absolutely necessary

### Responsive Design
- Mobile-first approach (design for mobile, enhance for desktop)
- Use Tailwind responsive prefixes (sm:, md:, lg:, xl:, 2xl:)
- Test on real devices, not just browser DevTools
- Implement proper touch targets (minimum 44x44px)
- Use responsive images with proper `sizes` attribute

## Anti-Patterns to Avoid

❌ Making entire pages client components unnecessarily
❌ Fetching data in useEffect instead of Server Components or React Query
❌ Using `any` type in TypeScript
❌ Importing heavy libraries without code splitting
❌ Putting business logic directly in components
❌ Skipping loading and error states
❌ Not validating user input
❌ Ignoring accessibility requirements
❌ Not testing on real mobile devices
❌ Committing secrets or sensitive data to git
❌ Using standard `<img>` instead of `<Image>`
❌ Creating request waterfalls (sequential fetching)
❌ Excessive prop drilling (use context or state management)
❌ Not handling edge cases (empty states, errors, loading)