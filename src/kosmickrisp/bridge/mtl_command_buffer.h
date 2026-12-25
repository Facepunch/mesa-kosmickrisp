/*
 * Copyright 2025 LunarG, Inc.
 * Copyright 2025 Google LLC
 * SPDX-License-Identifier: MIT
 */

#ifndef MTL_COMMAND_BUFFER_H
#define MTL_COMMAND_BUFFER_H 1

#include "mtl_types.h"

#include <stdint.h>

void mtl_command_allocator_reset(mtl_command_allocator *allocator);

void mtl_begin_command_buffer(mtl_command_buffer *command_buffer,
                              mtl_command_allocator *allocator);
void mtl_end_command_buffer(mtl_command_buffer *command_buffer);

void mtl_command_resolve_counter_heap(mtl_command_buffer *command_buffer,
                                      mtl_counter_heap *heap,
                                      uint32_t first_index, uint32_t count,
                                      uint64_t dst_addr);

void mtl_command_buffer_set_label(mtl_command_buffer *cb, const char *label);

/* A buffer of draws the GPU encodes. They inherit all of their state from the
 * render encoder that executes them. */
mtl_indirect_command_buffer *
mtl_new_indirect_command_buffer(mtl_device *device, uint32_t max_commands);

uint64_t mtl_indirect_command_buffer_get_gpu_resource_id(
   mtl_indirect_command_buffer *icb);

#endif /* MTL_COMMAND_BUFFER_H */
