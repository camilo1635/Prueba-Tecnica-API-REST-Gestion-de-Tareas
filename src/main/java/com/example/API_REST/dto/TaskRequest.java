package com.example.API_REST.dto;

import com.example.API_REST.task.model.TaskStatus;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record TaskRequest(
        @NotBlank String title,
        String description,
        @NotNull TaskStatus status
) {}
