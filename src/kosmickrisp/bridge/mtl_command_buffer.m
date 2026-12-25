/*
 * Copyright 2025 LunarG, Inc.
 * Copyright 2025 Google LLC
 * SPDX-License-Identifier: MIT
 */

#include "mtl_command_buffer.h"

#include <Metal/MTL4BufferRange.h>
#include <Metal/MTL4CommandAllocator.h>
#include <Metal/MTL4CommandBuffer.h>
#include <Metal/MTL4Counters.h>
#include <Metal/MTLDevice.h>
#include <Metal/MTLIndirectCommandBuffer.h>

void
mtl_command_allocator_reset(mtl_command_allocator *allocator)
{
   @autoreleasepool {
      id<MTL4CommandAllocator> alloc = (id<MTL4CommandAllocator>)allocator;
      [alloc reset];
   }
}

void
mtl_begin_command_buffer(mtl_command_buffer *command_buffer,
                         mtl_command_allocator *allocator)
{
   @autoreleasepool {
      id<MTL4CommandBuffer> cmd_buf = (id<MTL4CommandBuffer>)command_buffer;
      id<MTL4CommandAllocator> alloc = (id<MTL4CommandAllocator>)allocator;
      [cmd_buf beginCommandBufferWithAllocator:alloc];
   }
}

void
mtl_end_command_buffer(mtl_command_buffer *command_buffer)
{
   @autoreleasepool {
      id<MTL4CommandBuffer> cmd_buf = (id<MTL4CommandBuffer>)command_buffer;
      [cmd_buf endCommandBuffer];
   }
}

void
mtl_command_resolve_counter_heap(mtl_command_buffer *command_buffer,
                                 mtl_counter_heap *heap, uint32_t first_index,
                                 uint32_t count, uint64_t dst_addr)
{
   @autoreleasepool {
      id<MTL4CommandBuffer> cmd_buf = (id<MTL4CommandBuffer>)command_buffer;
      id<MTL4CounterHeap> h = (id<MTL4CounterHeap>)heap;
      MTL4BufferRange range = {
         .bufferAddress = dst_addr,
         .length = count * sizeof(MTL4TimestampHeapEntry),
      };
      [cmd_buf resolveCounterHeap:h
                        withRange:NSMakeRange(first_index, count)
                       intoBuffer:range
                        waitFence:nil
                      updateFence:nil];
   }
}

void
mtl_command_buffer_set_label(mtl_command_buffer *command_buffer,
                             const char *label)
{
   @autoreleasepool {
      id<MTL4CommandBuffer> cb = (id<MTL4CommandBuffer>)command_buffer;
      cb.label = @(label);
   }
}

mtl_indirect_command_buffer *
mtl_new_indirect_command_buffer(mtl_device *device, uint32_t max_commands)
{
   @autoreleasepool {
      id<MTLDevice> dev = (id<MTLDevice>)device;
      MTLIndirectCommandBufferDescriptor *desc =
         [[MTLIndirectCommandBufferDescriptor new] autorelease];
      desc.commandTypes =
         MTLIndirectCommandTypeDraw | MTLIndirectCommandTypeDrawIndexed;
      desc.inheritPipelineState = YES;
      desc.inheritBuffers = YES;
      desc.inheritDepthStencilState = YES;
      desc.inheritDepthBias = YES;
      desc.inheritDepthClipMode = YES;
      desc.inheritCullMode = YES;
      desc.inheritFrontFacingWinding = YES;
      desc.inheritTriangleFillMode = YES;
      desc.maxVertexBufferBindCount = 0;
      desc.maxFragmentBufferBindCount = 0;
      return [dev newIndirectCommandBufferWithDescriptor:desc
                                         maxCommandCount:max_commands
                                                 options:MTLResourceStorageModePrivate];
   }
}

uint64_t
mtl_indirect_command_buffer_get_gpu_resource_id(mtl_indirect_command_buffer *icb)
{
   @autoreleasepool {
      id<MTLIndirectCommandBuffer> buf = (id<MTLIndirectCommandBuffer>)icb;
      return buf.gpuResourceID._impl;
   }
}
