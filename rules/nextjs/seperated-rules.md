# Next.js Separated Architecture Rules

**Architecture Type:** Frontend with External Backend (BFF Pattern)

Use this configuration when:
- Backend API is separate (NestJS, Express, FastAPI, Go, Java, etc.)
- Next.js serves as frontend + optional thin BFF layer
- Multiple clients exist (web, mobile, desktop)
- Large-scale/enterprise applications
- Separate teams for frontend and backend

## Architecture Overview
```
┌──────────────────┐
│  Next.js App     │
│  (Frontend)      │
│                  │
│  Optional:       │
│  API Routes      │
│  (BFF Layer)     │
└────────┬─────────┘
         │ HTTP/REST/GraphQL
         │
┌────────▼─────────┐
│  Backend API     │
│  (NestJS/        │
│   Express/etc)   │
└────────┬─────────┘
         │
    ┌────▼────┐
    │   DB    │
    └─────────┘
```

## Project Structure
```
/app
  /api                  # Optional BFF layer (thin proxy/aggregation)
  /(auth)              # Auth pages
  /(dashboard)         # Main app routes
  layout.tsx
  page.tsx
/lib
  /api                 # API client for backend communication
    client.ts          # Fetch wrapper
    endpoints.ts       # API endpoint definitions
  /schemas             # Frontend validation schemas (Zod)
  /hooks               # React hooks (including data fetching)
  /utils               # Utility functions
/components
  /ui                  # Base UI components
  /features            # Feature-specific components
/stores                # Zustand stores (client state only)
/types                 # TypeScript types
```

## Core Principles

### CRITICAL RULES
- ❌ NEVER connect to database from Next.js
- ❌ NEVER implement business logic in Next.js
- ❌ NEVER use database ORM (Prisma/Drizzle) in Next.js
- ✅ ALWAYS call backend API for data operations
- ✅ Use Next.js API routes ONLY for BFF patterns (optional)
- ✅ Keep Next.js focused on UI/UX and presentation logic

## API Client Setup

### Centralized API Client
```typescript
// lib/api/client.ts
const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:4000/api';
const API_TIMEOUT = 30000; // 30 seconds

class APIError extends Error {
  constructor(
    public status: number,
    message: string,
    public data?: any
  ) {
    super(message);
    this.name = 'APIError';
  }
}

export async function apiClient<T>(
  endpoint: string,
  options?: RequestInit
): Promise<T> {
  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), API_TIMEOUT);

  try {
    const url = `${API_BASE_URL}${endpoint}`;
    
    const response = await fetch(url, {
      ...options,
      signal: controller.signal,
      headers: {
        'Content-Type': 'application/json',
        ...options?.headers,
      },
      credentials: 'include', // Include cookies
    });

    clearTimeout(timeoutId);

    if (!response.ok) {
      const error = await response.json().catch(() => ({}));
      throw new APIError(
        response.status,
        error.message || 'API request failed',
        error
      );
    }

    return response.json();
  } catch (error) {
    clearTimeout(timeoutId);
    
    if (error.name === 'AbortError') {
      throw new APIError(408, 'Request timeout');
    }
    
    if (error instanceof APIError) {
      throw error;
    }
    
    throw new APIError(500, 'Network error');
  }
}

// Convenience methods
export const api = {
  get: <T>(endpoint: string, options?: RequestInit) =>
    apiClient<T>(endpoint, { ...options, method: 'GET' }),

  post: <T>(endpoint: string, data?: any, options?: RequestInit) =>
    apiClient<T>(endpoint, {
      ...options,
      method: 'POST',
      body: JSON.stringify(data),
    }),

  put: <T>(endpoint: string, data?: any, options?: RequestInit) =>
    apiClient<T>(endpoint, {
      ...options,
      method: 'PUT',
      body: JSON.stringify(data),
    }),

  patch: <T>(endpoint: string, data?: any, options?: RequestInit) =>
    apiClient<T>(endpoint, {
      ...options,
      method: 'PATCH',
      body: JSON.stringify(data),
    }),

  delete: <T>(endpoint: string, options?: RequestInit) =>
    apiClient<T>(endpoint, { ...options, method: 'DELETE' }),
};
```

### API Endpoints Definition
```typescript
// lib/api/endpoints.ts
export const endpoints = {
  // Auth
  login: '/auth/login',
  logout: '/auth/logout',
  register: '/auth/register',
  me: '/auth/me',
  
  // Products
  products: '/products',
  product: (id: string) => `/products/${id}`,
  
  // Users
  users: '/users',
  user: (id: string) => `/users/${id}`,
} as const;
```

## Data Fetching with React Query

### Setup
```typescript
// app/providers.tsx
'use client';

import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ReactQueryDevtools } from '@tanstack/react-query-devtools';
import { useState } from 'react';

export function Providers({ children }: { children: React.ReactNode }) {
  const [queryClient] = useState(
    () =>
      new QueryClient({
        defaultOptions: {
          queries: {
            staleTime: 60 * 1000, // 1 minute
            cacheTime: 5 * 60 * 1000, // 5 minutes
            refetchOnWindowFocus: false,
            retry: 1,
          },
        },
      })
  );

  return (
    <QueryClientProvider client={queryClient}>
      {children}
      <ReactQueryDevtools initialIsOpen={false} />
    </QueryClientProvider>
  );
}
```

### Custom Hooks for Data Fetching
```typescript
// hooks/use-products.ts
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { api } from '@/lib/api/client';
import { endpoints } from '@/lib/api/endpoints';
import type { Product, CreateProduct } from '@/types/product';

export function useProducts(filters?: {
  category?: string;
  page?: number;
}) {
  return useQuery({
    queryKey: ['products', filters],
    queryFn: async () => {
      const params = new URLSearchParams();
      if (filters?.category) params.set('category', filters.category);
      if (filters?.page) params.set('page', filters.page.toString());
      
      const query = params.toString() ? `?${params.toString()}` : '';
      return api.get<Product[]>(`${endpoints.products}${query}`);
    },
  });
}

export function useProduct(id: string) {
  return useQuery({
    queryKey: ['products', id],
    queryFn: () => api.get<Product>(endpoints.product(id)),
    enabled: !!id,
  });
}

export function useCreateProduct() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (data: CreateProduct) =>
      api.post<Product>(endpoints.products, data),
    onSuccess: () => {
      // Invalidate and refetch products
      queryClient.invalidateQueries({ queryKey: ['products'] });
    },
    onError: (error) => {
      console.error('Failed to create product:', error);
    },
  });
}

export function useUpdateProduct() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: Partial<Product> }) =>
      api.patch<Product>(endpoints.product(id), data),
    onSuccess: (_, variables) => {
      queryClient.invalidateQueries({ queryKey: ['products'] });
      queryClient.invalidateQueries({ queryKey: ['products', variables.id] });
    },
  });
}

export function useDeleteProduct() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (id: string) => api.delete(endpoints.product(id)),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['products'] });
    },
  });
}
```

### Using in Components
```typescript
// components/product-list.tsx
'use client';

import { useProducts } from '@/hooks/use-products';

export function ProductList() {
  const { data: products, isLoading, error } = useProducts();

  if (isLoading) return <ProductListSkeleton />;
  if (error) return <ErrorMessage error={error} />;
  if (!products?.length) return <EmptyState />;

  return (
    <div className="grid grid-cols-3 gap-4">
      {products.map((product) => (
        <ProductCard key={product.id} product={product} />
      ))}
    </div>
  );
}
```

## Server Components with Backend API

Fetch from backend in Server Components:
```typescript
// app/products/page.tsx
import { api } from '@/lib/api/client';
import { endpoints } from '@/lib/api/endpoints';
import { ProductList } from '@/components/product-list';

async function getProducts() {
  try {
    return await api.get(endpoints.products);
  } catch (error) {
    console.error('Failed to fetch products:', error);
    return [];
  }
}

export default async function ProductsPage() {
  const products = await getProducts();

  return (
    <div>
      <h1>Products</h1>
      <ProductList initialData={products} />
    </div>
  );
}
```

## BFF Layer (Optional)

Use Next.js API routes as a thin BFF layer when you need to:
- Aggregate multiple backend API calls
- Transform backend responses for frontend
- Handle cookies/sessions
- Avoid CORS issues

### BFF Example: Aggregation
```typescript
// app/api/dashboard/route.ts
import { NextRequest, NextResponse } from 'next/server';
import { api } from '@/lib/api/client';
import { endpoints } from '@/lib/api/endpoints';

export async function GET(request: NextRequest) {
  try {
    // Get auth token from cookie
    const token = request.cookies.get('auth-token')?.value;
    
    if (!token) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
    }

    // Aggregate multiple backend calls in parallel
    const [user, products, orders, analytics] = await Promise.all([
      api.get(endpoints.me, {
        headers: { Authorization: `Bearer ${token}` },
      }),
      api.get(endpoints.products, {
        headers: { Authorization: `Bearer ${token}` },
      }),
      api.get('/orders/recent', {
        headers: { Authorization: `Bearer ${token}` },
      }),
      api.get('/analytics/summary', {
        headers: { Authorization: `Bearer ${token}` },
      }),
    ]);

    // Transform for frontend
    return NextResponse.json({
      user,
      recentProducts: products.slice(0, 5),
      recentOrders: orders.slice(0, 10),
      stats: {
        totalOrders: analytics.totalOrders,
        revenue: analytics.revenue,
        growth: analytics.growth,
      },
    });
  } catch (error) {
    console.error('Dashboard API error:', error);
    return NextResponse.json(
      { error: 'Failed to fetch dashboard data' },
      { status: 500 }
    );
  }
}
```

### BFF Example: Proxy with Auth
```typescript
// app/api/products/route.ts
import { NextRequest, NextResponse } from 'next/server';
import { api } from '@/lib/api/client';
import { endpoints } from '@/lib/api/endpoints';

export async function GET(request: NextRequest) {
  try {
    const token = request.cookies.get('auth-token')?.value;
    
    // Forward query params
    const searchParams = request.nextUrl.searchParams;
    const query = searchParams.toString() ? `?${searchParams.toString()}` : '';

    // Proxy to backend with auth
    const data = await api.get(`${endpoints.products}${query}`, {
      headers: token ? { Authorization: `Bearer ${token}` } : {},
    });

    return NextResponse.json(data);
  } catch (error) {
    console.error('Products API error:', error);
    return NextResponse.json(
      { error: 'Failed to fetch products' },
      { status: 500 }
    );
  }
}

export async function POST(request: NextRequest) {
  try {
    const token = request.cookies.get('auth-token')?.value;
    
    if (!token) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
    }

    const body = await request.json();

    const data = await api.post(endpoints.products, body, {
      headers: { Authorization: `Bearer ${token}` },
    });

    return NextResponse.json(data, { status: 201 });
  } catch (error) {
    console.error('Create product error:', error);
    return NextResponse.json(
      { error: 'Failed to create product' },
      { status: 500 }
    );
  }
}
```

## Authentication

### Cookie-Based Auth (Recommended for BFF)
```typescript
// lib/auth/client.ts
import { api } from '@/lib/api/client';

export async function login(email: string, password: string) {
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password }),
    credentials: 'include', // Important: include cookies
  });

  if (!response.ok) {
    throw new Error('Login failed');
  }

  return response.json();
}

export async function logout() {
  await fetch(`${process.env.NEXT_PUBLIC_API_URL}/auth/logout`, {
    method: 'POST',
    credentials: 'include',
  });
}

export async function getCurrentUser() {
  return api.get('/auth/me');
}
```

### Auth Context
```typescript
// contexts/auth-context.tsx
'use client';

import { createContext, useContext, useEffect, useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { getCurrentUser } from '@/lib/auth/client';
import type { User } from '@/types/user';

interface AuthContextType {
  user: User | null;
  isLoading: boolean;
  isAuthenticated: boolean;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const { data: user, isLoading } = useQuery({
    queryKey: ['auth', 'me'],
    queryFn: getCurrentUser,
    retry: false,
    staleTime: 5 * 60 * 1000, // 5 minutes
  });

  return (
    <AuthContext.Provider
      value={{
        user: user || null,
        isLoading,
        isAuthenticated: !!user,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (context === undefined) {
    throw new Error('useAuth must be used within AuthProvider');
  }
  return context;
}
```

## Error Handling

### Centralized Error Handler
```typescript
// lib/api/error-handler.ts
import { APIError } from './client';

export function handleAPIError(error: unknown) {
  if (error instanceof APIError) {
    switch (error.status) {
      case 401:
        // Redirect to login
        window.location.href = '/login';
        break;
      case 403:
        return 'You do not have permission to perform this action';
      case 404:
        return 'Resource not found';
      case 422:
        return error.data?.message || 'Validation error';
      case 500:
        return 'Server error. Please try again later';
      default:
        return error.message;
    }
  }

  return 'An unexpected error occurred';
}
```

## File Uploads

Forward uploads to backend:
```typescript
// app/api/upload/route.ts
import { NextRequest, NextResponse } from 'next/server';

export async function POST(request: NextRequest) {
  try {
    const token = request.cookies.get('auth-token')?.value;
    
    if (!token) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
    }

    const formData = await request.formData();

    // Forward to backend
    const response = await fetch(
      `${process.env.BACKEND_API_URL}/upload`,
      {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${token}`,
        },
        body: formData,
      }
    );

    if (!response.ok) {
      throw new Error('Upload failed');
    }

    const data = await response.json();
    return NextResponse.json(data);
  } catch (error) {
    console.error('Upload error:', error);
    return NextResponse.json({ error: 'Upload failed' }, { status: 500 });
  }
}
```

## WebSocket/Real-time

For real-time features, connect directly to backend WebSocket:
```typescript
// lib/websocket/client.ts
import { io, Socket } from 'socket.io-client';

let socket: Socket | null = null;

export function connectWebSocket(token: string) {
  if (socket?.connected) return socket;

  socket = io(process.env.NEXT_PUBLIC_WS_URL!, {
    auth: { token },
    transports: ['websocket'],
  });

  socket.on('connect', () => {
    console.log('WebSocket connected');
  });

  socket.on('disconnect', () => {
    console.log('WebSocket disconnected');
  });

  return socket;
}

export function disconnectWebSocket() {
  socket?.disconnect();
  socket = null;
}

export function getSocket() {
  return socket;
}
```

## Environment Variables
```bash
# .env.local
# Backend API URL
NEXT_PUBLIC_API_URL=http://localhost:4000/api

# WebSocket URL (if using real-time)
NEXT_PUBLIC_WS_URL=http://localhost:4000

# Public app URL
NEXT_PUBLIC_APP_URL=http://localhost:3000
```

## Rules Specific to Separated Architecture

✅ **DO:**
- Call backend API for all data operations
- Use API client wrapper for all requests
- Use React Query for client-side data management
- Implement proper error handling for API calls
- Use BFF pattern sparingly and only when beneficial
- Forward authentication headers to backend
- Handle cookies properly for auth
- Implement request/response interceptors if needed
- Cache backend responses appropriately
- Use TypeScript types that match backend API

❌ **DON'T:**
- Connect to database from Next.js
- Implement business logic in Next.js
- Use database ORM in Next.js
- Duplicate backend logic in frontend
- Make Next.js API routes complex
- Store sensitive secrets in Next.js
- Try to replace backend functionality
- Make unnecessary API proxy routes
- Forget to handle authentication tokens
- Skip error handling for API calls

## Backend Communication Checklist

- [ ] API client properly configured with base URL
- [ ] Authentication tokens forwarded correctly
- [ ] Proper error handling for all API calls
- [ ] React Query setup for data fetching
- [ ] Request/response types match backend
- [ ] CORS handled properly (either in backend or BFF)
- [ ] Loading and error states implemented
- [ ] Optimistic updates where appropriate
- [ ] Request retry logic in place
- [ ] API timeout handling implemented