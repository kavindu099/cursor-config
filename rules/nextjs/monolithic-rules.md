# Next.js Monolithic Architecture Rules

**Architecture Type:** Monolithic (Next.js handles frontend + backend + database)

Use this configuration when:
- Building a complete application in Next.js
- Next.js API routes connect directly to database
- No separate backend service exists
- Small to medium-sized applications
- Single team managing full stack

## Architecture Overview
```
┌─────────────────────┐
│   Next.js App       │
│ ┌─────────────────┐ │
│ │   Frontend      │ │
│ │   (React)       │ │
│ └─────────────────┘ │
│ ┌─────────────────┐ │
│ │   API Routes    │ │
│ │   (Backend)     │ │
│ └─────────────────┘ │
└──────────┬──────────┘
           │
    ┌──────▼──────┐
    │  Database   │
    └─────────────┘
```

## Project Structure
```
/app
  /api                  # Backend API routes
    /auth              # Authentication endpoints
    /users             # User CRUD operations
    /products          # Product operations
    /[resource]        # Other resources
  /(auth)              # Auth pages (login, register)
  /(dashboard)         # Protected dashboard routes
  layout.tsx
  page.tsx
/lib
  /db                  # Database client & connection
  /services            # Business logic services
  /validations         # Zod schemas
  /utils               # Utility functions
  /auth                # Authentication utilities
/prisma                # Prisma schema & migrations
  schema.prisma
  /migrations
/components
  /ui                  # Base UI components
  /features            # Feature-specific components
/stores                # Zustand stores (client state only)
/types                 # Shared TypeScript types
```

## Database Setup

### Prisma Configuration (Recommended)
```typescript
// lib/db/client.ts
import { PrismaClient } from '@prisma/client';

const globalForPrisma = globalThis as unknown as {
  prisma: PrismaClient | undefined;
};

export const db = globalForPrisma.prisma ?? new PrismaClient({
  log: process.env.NODE_ENV === 'development' ? ['query', 'error', 'warn'] : ['error'],
});

if (process.env.NODE_ENV !== 'production') {
  globalForPrisma.prisma = db;
}
```
```prisma
// prisma/schema.prisma
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model User {
  id        String   @id @default(cuid())
  email     String   @unique
  name      String?
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
}
```

### Database Best Practices
- Use connection pooling in production
- Implement proper indexes for frequently queried fields
- Use transactions for multi-step operations
- Handle database errors gracefully
- Use migrations for schema changes (never manually edit database)
- Implement soft deletes for important records
- Use proper data types (TIMESTAMPTZ, JSONB, etc.)

## API Routes Implementation

### Standard CRUD Pattern
```typescript
// app/api/products/route.ts
import { NextRequest, NextResponse } from 'next/server';
import { db } from '@/lib/db/client';
import { CreateProductSchema } from '@/lib/validations/product';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth/config';

export async function GET(request: NextRequest) {
  try {
    // Optional: Check authentication
    const session = await getServerSession(authOptions);
    if (!session) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
    }

    // Get query params
    const searchParams = request.nextUrl.searchParams;
    const page = parseInt(searchParams.get('page') || '1');
    const limit = parseInt(searchParams.get('limit') || '10');
    const skip = (page - 1) * limit;

    // Fetch from database
    const [products, total] = await Promise.all([
      db.product.findMany({
        skip,
        take: limit,
        orderBy: { createdAt: 'desc' },
      }),
      db.product.count(),
    ]);

    return NextResponse.json({
      products,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    });
  } catch (error) {
    console.error('GET /api/products error:', error);
    return NextResponse.json(
      { error: 'Failed to fetch products' },
      { status: 500 }
    );
  }
}

export async function POST(request: NextRequest) {
  try {
    // Check authentication
    const session = await getServerSession(authOptions);
    if (!session) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
    }

    // Parse and validate body
    const body = await request.json();
    const validatedData = CreateProductSchema.parse(body);

    // Create in database
    const product = await db.product.create({
      data: {
        ...validatedData,
        userId: session.user.id,
      },
    });

    return NextResponse.json(product, { status: 201 });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return NextResponse.json(
        { error: 'Validation failed', issues: error.issues },
        { status: 400 }
      );
    }

    console.error('POST /api/products error:', error);
    return NextResponse.json(
      { error: 'Failed to create product' },
      { status: 500 }
    );
  }
}
```

### Dynamic Routes
```typescript
// app/api/products/[id]/route.ts
import { NextRequest, NextResponse } from 'next/server';
import { db } from '@/lib/db/client';

export async function GET(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    const product = await db.product.findUnique({
      where: { id: params.id },
      include: { category: true, user: true },
    });

    if (!product) {
      return NextResponse.json(
        { error: 'Product not found' },
        { status: 404 }
      );
    }

    return NextResponse.json(product);
  } catch (error) {
    console.error('GET /api/products/[id] error:', error);
    return NextResponse.json(
      { error: 'Failed to fetch product' },
      { status: 500 }
    );
  }
}

export async function PATCH(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    const session = await getServerSession(authOptions);
    if (!session) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
    }

    const body = await request.json();
    const validatedData = UpdateProductSchema.parse(body);

    const product = await db.product.update({
      where: { id: params.id },
      data: validatedData,
    });

    return NextResponse.json(product);
  } catch (error) {
    console.error('PATCH /api/products/[id] error:', error);
    return NextResponse.json(
      { error: 'Failed to update product' },
      { status: 500 }
    );
  }
}

export async function DELETE(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    const session = await getServerSession(authOptions);
    if (!session) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
    }

    await db.product.delete({
      where: { id: params.id },
    });

    return NextResponse.json({ success: true });
  } catch (error) {
    console.error('DELETE /api/products/[id] error:', error);
    return NextResponse.json(
      { error: 'Failed to delete product' },
      { status: 500 }
    );
  }
}
```

## Server Actions (Preferred for Mutations)

Server Actions provide a better DX for form submissions and mutations:
```typescript
// app/actions/products.ts
'use server';

import { db } from '@/lib/db/client';
import { revalidatePath, revalidateTag } from 'next/cache';
import { CreateProductSchema } from '@/lib/validations/product';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth/config';

export async function createProduct(formData: FormData) {
  try {
    const session = await getServerSession(authOptions);
    if (!session) {
      return { error: 'Unauthorized' };
    }

    const validatedData = CreateProductSchema.parse({
      name: formData.get('name'),
      description: formData.get('description'),
      price: Number(formData.get('price')),
      category: formData.get('category'),
    });

    const product = await db.product.create({
      data: {
        ...validatedData,
        userId: session.user.id,
      },
    });

    // Revalidate cached data
    revalidatePath('/products');
    revalidateTag('products');

    return { success: true, product };
  } catch (error) {
    console.error('createProduct error:', error);
    return { error: 'Failed to create product' };
  }
}

export async function updateProduct(id: string, formData: FormData) {
  try {
    const session = await getServerSession(authOptions);
    if (!session) {
      return { error: 'Unauthorized' };
    }

    const product = await db.product.update({
      where: { id },
      data: {
        name: formData.get('name') as string,
        price: Number(formData.get('price')),
      },
    });

    revalidatePath('/products');
    revalidateTag('products');

    return { success: true, product };
  } catch (error) {
    console.error('updateProduct error:', error);
    return { error: 'Failed to update product' };
  }
}

export async function deleteProduct(id: string) {
  try {
    const session = await getServerSession(authOptions);
    if (!session) {
      return { error: 'Unauthorized' };
    }

    await db.product.delete({ where: { id } });

    revalidatePath('/products');
    revalidateTag('products');

    return { success: true };
  } catch (error) {
    console.error('deleteProduct error:', error);
    return { error: 'Failed to delete product' };
  }
}
```

## Business Logic Layer

Keep business logic separate from API routes:
```typescript
// lib/services/product-service.ts
import { db } from '@/lib/db/client';
import type { CreateProduct, UpdateProduct } from '@/lib/validations/product';

export class ProductService {
  static async getAll(filters?: {
    category?: string;
    minPrice?: number;
    maxPrice?: number;
  }) {
    return db.product.findMany({
      where: {
        ...(filters?.category && { category: filters.category }),
        ...(filters?.minPrice && { price: { gte: filters.minPrice } }),
        ...(filters?.maxPrice && { price: { lte: filters.maxPrice } }),
      },
      include: { category: true },
      orderBy: { createdAt: 'desc' },
    });
  }

  static async getById(id: string) {
    const product = await db.product.findUnique({
      where: { id },
      include: { category: true, user: true },
    });

    if (!product) {
      throw new Error('Product not found');
    }

    return product;
  }

  static async create(data: CreateProduct, userId: string) {
    return db.product.create({
      data: { ...data, userId },
    });
  }

  static async update(id: string, data: UpdateProduct) {
    return db.product.update({
      where: { id },
      data,
    });
  }

  static async delete(id: string) {
    return db.product.delete({ where: { id } });
  }
}
```

Then use in API routes:
```typescript
// app/api/products/route.ts
import { ProductService } from '@/lib/services/product-service';

export async function GET() {
  try {
    const products = await ProductService.getAll();
    return NextResponse.json(products);
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
```

## Authentication

### NextAuth Setup (Recommended)
```typescript
// lib/auth/config.ts
import { NextAuthOptions } from 'next-auth';
import CredentialsProvider from 'next-auth/providers/credentials';
import { PrismaAdapter } from '@auth/prisma-adapter';
import { db } from '@/lib/db/client';
import bcrypt from 'bcryptjs';

export const authOptions: NextAuthOptions = {
  adapter: PrismaAdapter(db),
  session: {
    strategy: 'jwt',
  },
  pages: {
    signIn: '/login',
    signOut: '/logout',
    error: '/error',
  },
  providers: [
    CredentialsProvider({
      name: 'credentials',
      credentials: {
        email: { label: 'Email', type: 'email' },
        password: { label: 'Password', type: 'password' },
      },
      async authorize(credentials) {
        if (!credentials?.email || !credentials?.password) {
          throw new Error('Invalid credentials');
        }

        const user = await db.user.findUnique({
          where: { email: credentials.email },
        });

        if (!user || !user.hashedPassword) {
          throw new Error('Invalid credentials');
        }

        const isValid = await bcrypt.compare(
          credentials.password,
          user.hashedPassword
        );

        if (!isValid) {
          throw new Error('Invalid credentials');
        }

        return {
          id: user.id,
          email: user.email,
          name: user.name,
        };
      },
    }),
  ],
  callbacks: {
    async jwt({ token, user }) {
      if (user) {
        token.id = user.id;
      }
      return token;
    },
    async session({ session, token }) {
      if (session.user) {
        session.user.id = token.id as string;
      }
      return session;
    },
  },
};
```

### Protecting Routes
```typescript
// middleware.ts
import { withAuth } from 'next-auth/middleware';

export default withAuth({
  pages: {
    signIn: '/login',
  },
});

export const config = {
  matcher: ['/dashboard/:path*', '/api/protected/:path*'],
};
```

## Database Transactions

For multi-step operations:
```typescript
// lib/services/order-service.ts
import { db } from '@/lib/db/client';

export class OrderService {
  static async createOrder(userId: string, items: CartItem[]) {
    return db.$transaction(async (tx) => {
      // 1. Create order
      const order = await tx.order.create({
        data: {
          userId,
          total: items.reduce((sum, item) => sum + item.price * item.quantity, 0),
        },
      });

      // 2. Create order items
      await tx.orderItem.createMany({
        data: items.map((item) => ({
          orderId: order.id,
          productId: item.productId,
          quantity: item.quantity,
          price: item.price,
        })),
      });

      // 3. Update product inventory
      for (const item of items) {
        await tx.product.update({
          where: { id: item.productId },
          data: {
            stock: { decrement: item.quantity },
          },
        });
      }

      return order;
    });
  }
}
```

## Background Jobs

For long-running tasks:
```typescript
// lib/jobs/email-job.ts
import { Queue, Worker } from 'bullmq';

const emailQueue = new Queue('emails', {
  connection: {
    host: process.env.REDIS_HOST,
    port: Number(process.env.REDIS_PORT),
  },
});

export async function sendEmail(to: string, subject: string, body: string) {
  await emailQueue.add('send-email', {
    to,
    subject,
    body,
  });
}

// Worker (separate process or API route)
const worker = new Worker('emails', async (job) => {
  const { to, subject, body } = job.data;
  // Send email logic here
  await emailService.send(to, subject, body);
});
```

## File Uploads
```typescript
// app/api/upload/route.ts
import { NextRequest, NextResponse } from 'next/server';
import { writeFile } from 'fs/promises';
import path from 'path';

export async function POST(request: NextRequest) {
  try {
    const formData = await request.formData();
    const file = formData.get('file') as File;

    if (!file) {
      return NextResponse.json({ error: 'No file provided' }, { status: 400 });
    }

    const bytes = await file.arrayBuffer();
    const buffer = Buffer.from(bytes);

    // Save to file system or upload to S3
    const uploadDir = path.join(process.cwd(), 'public/uploads');
    const filePath = path.join(uploadDir, file.name);
    
    await writeFile(filePath, buffer);

    return NextResponse.json({
      success: true,
      url: `/uploads/${file.name}`,
    });
  } catch (error) {
    console.error('Upload error:', error);
    return NextResponse.json({ error: 'Upload failed' }, { status: 500 });
  }
}
```

## Environment Variables
```bash
# .env
# Database
DATABASE_URL="postgresql://user:password@localhost:5432/mydb"

# NextAuth
NEXTAUTH_SECRET="your-secret-key"
NEXTAUTH_URL="http://localhost:3000"

# Optional: Redis for caching/sessions
REDIS_URL="redis://localhost:6379"

# Optional: Email
SMTP_HOST="smtp.gmail.com"
SMTP_PORT="587"
SMTP_USER="your-email@gmail.com"
SMTP_PASSWORD="your-password"

# Optional: Storage
AWS_ACCESS_KEY_ID="your-key"
AWS_SECRET_ACCESS_KEY="your-secret"
AWS_REGION="us-east-1"
AWS_S3_BUCKET="your-bucket"
```

## Rules Specific to Monolithic Architecture

✅ **DO:**
- Use Prisma or Drizzle ORM for type-safe database access
- Implement business logic in `/lib/services` layer
- Use Server Actions for form submissions and mutations
- Implement proper database transactions for multi-step operations
- Use connection pooling in production
- Create database indexes for frequently queried fields
- Implement proper error handling and logging
- Use middleware for authentication on protected routes
- Implement rate limiting on API routes
- Keep API routes thin - delegate to service layer

❌ **DON'T:**
- Put complex business logic directly in API routes
- Make database queries directly in components (use Server Components or API routes)
- Skip validation on API inputs
- Forget to handle database connection errors
- Use raw SQL unless absolutely necessary (use ORM)
- Store passwords in plain text (always hash)
- Skip database migrations
- Forget to implement proper authorization checks
- Leave debug logs in production
- Expose sensitive data in API responses