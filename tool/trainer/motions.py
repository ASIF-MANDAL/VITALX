"""Unified registry of all 28 VITALX IK exercise motions."""
from motion_lower import LOWER_MOTIONS
from motion_upper import UPPER_MOTIONS
from motion_core import CORE_MOTIONS
from motion_full import FULL_MOTIONS

ALL_MOTIONS = {}
ALL_MOTIONS.update(LOWER_MOTIONS)
ALL_MOTIONS.update(UPPER_MOTIONS)
ALL_MOTIONS.update(CORE_MOTIONS)
ALL_MOTIONS.update(FULL_MOTIONS)
